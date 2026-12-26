import type { FastifyInstance } from 'fastify';
import { randomUUID } from 'node:crypto';
import { z } from 'zod';
import { kolam, satu, transaksi, type Db } from '../db.js';
import { Gagal } from '../kesalahan.js';
import { kirimOtp, kodeUntukAplikasi } from '../layanan/otp.js';
import { cocokSandi, hash, hashSandi, kodeOtp, sandiTiruan, tokenAcak } from '../pustaka/sandi.js';
import { alamat, baca, kataSandi, noHp, teks } from '../pustaka/skema.js';
import { buatSesi, tokenDari, wajibMasuk, type Pengguna } from '../sesi.js';
import { alamatUtama, tambahAlamat } from './alamat.js';

const MENIT_BERLAKU = 5;
const MAKS_PERCOBAAN = 5;
const JEDA_KIRIM_DETIK = 30;

export const kategoriUsaha = ['Pedagang Pangan', 'UMKM Kuliner', 'Katering', 'Lainnya'] as const;

const dasar = { nama: teks('Nama', 60), noHp, kataSandi, alamat };
const skemaDaftar = z.discriminatedUnion('peran', [
  z.object({ peran: z.literal('pembeli'), ...dasar }),
  z.object({ peran: z.literal('penjual'), ...dasar, namaUsaha: teks('Nama usaha', 80), kategoriUsaha: z.enum(kategoriUsaha) }),
]);

type BarisOtp = {
  id: string;
  tujuan: 'masuk' | 'sandi';
  no_hp: string;
  pengguna_id: number | null;
  kode_hash: string;
  percobaan: number;
  kedaluwarsa: boolean;
  baru_dikirim: boolean;
  dipakai_pada: Date | null;
  izin_hash: string | null;
};

async function buatOtp(db: Db, tujuan: 'masuk' | 'sandi', nomor: string, penggunaId: number | null) {
  const id = randomUUID();
  const kode = kodeOtp();
  await db.query(
    `INSERT INTO otp (id, tujuan, no_hp, pengguna_id, kode_hash, berlaku_sampai)
     VALUES ($1, $2, $3, $4, $5, now() + make_interval(mins => $6))`,
    [id, tujuan, nomor, penggunaId, hash(id + kode), MENIT_BERLAKU],
  );
  if (penggunaId === null) return { otpId: id };
  await kirimOtp(nomor, kode);
  return { otpId: id, kodeUji: kodeUntukAplikasi(kode) };
}

const ambilOtp = (db: Db, id: string) =>
  satu<BarisOtp>(
    db,
    `SELECT *, berlaku_sampai < now() AS kedaluwarsa,
            dikirim_pada > now() - make_interval(secs => ${JEDA_KIRIM_DETIK}) AS baru_dikirim
     FROM otp WHERE id = $1 FOR UPDATE`,
    [id],
  );

export async function dataPengguna(db: Db, p: Pengguna) {
  return {
    id: p.id,
    peran: p.peran,
    nama: p.nama,
    noHp: p.no_hp,
    namaUsaha: p.nama_usaha,
    kategoriUsaha: p.kategori_usaha,
    alamat: await alamatUtama(db, p.id),
  };
}

const penggunaDenganId = async (db: Db, id: number) =>
  (await satu<Pengguna>(db, 'SELECT id, peran, nama, no_hp, nama_usaha, kategori_usaha FROM pengguna WHERE id = $1', [id]))!;

export async function ruteAkun(app: FastifyInstance) {
  const ketat = { config: { rateLimit: { max: 10, timeWindow: '1 minute' } } };

  app.post('/auth/daftar', ketat, async (req, res) => {
    const d = baca(skemaDaftar, req.body);
    const sandi = await hashSandi(d.kataSandi);
    const hasil = await transaksi(async (db) => {
      const baru = await satu<{ id: number }>(
        db,
        `INSERT INTO pengguna (peran, nama, no_hp, kata_sandi, nama_usaha, kategori_usaha)
         VALUES ($1, $2, $3, $4, $5, $6) ON CONFLICT (no_hp) DO NOTHING RETURNING id`,
        [d.peran, d.nama, d.noHp, sandi, d.peran === 'penjual' ? d.namaUsaha : null, d.peran === 'penjual' ? d.kategoriUsaha : null],
      );
      if (!baru) throw new Gagal(409, 'Nomor handphone sudah terdaftar. Silakan masuk.');
      await tambahAlamat(db, baru.id, d.alamat, true);
      return { token: await buatSesi(db, baru.id), pengguna: await dataPengguna(db, await penggunaDenganId(db, baru.id)) };
    });
    return res.code(201).send(hasil);
  });

  app.post('/auth/masuk', ketat, async (req) => {
    const d = baca(z.object({ noHp, kataSandi: z.string().max(100) }), req.body);
    const akun = await satu<{ id: number; kata_sandi: string }>(kolam, 'SELECT id, kata_sandi FROM pengguna WHERE no_hp = $1', [d.noHp]);
    const cocok = await cocokSandi(d.kataSandi, akun?.kata_sandi ?? sandiTiruan);
    if (!akun || !cocok) throw new Gagal(401, 'Nomor handphone atau kata sandi salah');
    return buatOtp(kolam, 'masuk', d.noHp, akun.id);
  });

  app.post('/auth/lupa-sandi', ketat, async (req) => {
    const d = baca(z.object({ noHp }), req.body);
    const akun = await satu<{ id: number }>(kolam, 'SELECT id FROM pengguna WHERE no_hp = $1', [d.noHp]);
    return buatOtp(kolam, 'sandi', d.noHp, akun?.id ?? null);
  });

  app.post('/auth/otp/kirim-ulang', ketat, async (req) => {
    const d = baca(z.object({ otpId: z.uuid() }), req.body);
    return transaksi(async (db) => {
      const lama = await ambilOtp(db, d.otpId);
      if (!lama || lama.dipakai_pada) throw new Gagal(410, 'Sesi kode berakhir. Ulangi dari awal.');
      if (lama.baru_dikirim) throw new Gagal(429, `Tunggu ${JEDA_KIRIM_DETIK} detik sebelum meminta kode baru`);
      // Kode lama langsung tidak berlaku.
      await db.query('UPDATE otp SET dipakai_pada = now() WHERE id = $1', [lama.id]);
      return buatOtp(db, lama.tujuan, lama.no_hp, lama.pengguna_id);
    });
  });

  app.post('/auth/otp/verifikasi', ketat, async (req) => {
    const d = baca(z.object({ otpId: z.uuid(), kode: z.string().regex(/^\d{5}$/, 'Masukkan 5 angka kode OTP') }), req.body);
    // Kegagalan dikembalikan sebagai nilai supaya hitungan percobaan tetap tersimpan.
    const hasil = await transaksi(async (db) => {
      const otp = await ambilOtp(db, d.otpId);
      if (!otp || otp.dipakai_pada || otp.kedaluwarsa || otp.percobaan >= MAKS_PERCOBAAN) {
        return new Gagal(410, 'Kode sudah tidak berlaku. Minta kode baru.');
      }
      if (otp.pengguna_id === null || otp.kode_hash !== hash(otp.id + d.kode)) {
        await db.query('UPDATE otp SET percobaan = percobaan + 1 WHERE id = $1', [otp.id]);
        return new Gagal(422, 'Kode OTP salah');
      }
      const izin = otp.tujuan === 'sandi' ? tokenAcak() : null;
      await db.query('UPDATE otp SET dipakai_pada = now(), izin_hash = $2 WHERE id = $1', [otp.id, izin && hash(izin)]);
      if (izin) return { izin };
      const pengguna = await penggunaDenganId(db, otp.pengguna_id);
      return { token: await buatSesi(db, pengguna.id), pengguna: await dataPengguna(db, pengguna) };
    });
    if (hasil instanceof Gagal) throw hasil;
    return hasil;
  });

  app.post('/auth/sandi-baru', ketat, async (req, res) => {
    const d = baca(z.object({ izin: z.string().min(1), kataSandi }), req.body);
    const sandi = await hashSandi(d.kataSandi);
    await transaksi(async (db) => {
      const otp = await satu<{ pengguna_id: number }>(
        db,
        `UPDATE otp SET izin_hash = NULL WHERE izin_hash = $1 AND dipakai_pada > now() - interval '10 minutes' RETURNING pengguna_id`,
        [hash(d.izin)],
      );
      if (!otp) throw new Gagal(410, 'Sesi ubah kata sandi berakhir. Ulangi dari awal.');
      await db.query('UPDATE pengguna SET kata_sandi = $2 WHERE id = $1', [otp.pengguna_id, sandi]);
      // Semua perangkat harus masuk ulang.
      await db.query('DELETE FROM sesi WHERE pengguna_id = $1', [otp.pengguna_id]);
    });
    return res.code(204).send();
  });

  app.post('/auth/keluar', { preHandler: wajibMasuk() }, async (req, res) => {
    await kolam.query('DELETE FROM sesi WHERE token_hash = $1', [hash(tokenDari(req)!)]);
    return res.code(204).send();
  });

  app.get('/saya', { preHandler: wajibMasuk() }, (req) => dataPengguna(kolam, req.pengguna));

  app.patch('/saya', { preHandler: wajibMasuk() }, async (req) => {
    const d = baca(z.object({ nama: teks('Nama', 60) }), req.body);
    await kolam.query('UPDATE pengguna SET nama = $2 WHERE id = $1', [req.pengguna.id, d.nama]);
    return dataPengguna(kolam, { ...req.pengguna, nama: d.nama });
  });

  app.put('/saya/kata-sandi', { ...ketat, preHandler: wajibMasuk() }, async (req, res) => {
    const d = baca(z.object({ lama: z.string().max(100), baru: kataSandi }), req.body);
    const akun = await satu<{ kata_sandi: string }>(kolam, 'SELECT kata_sandi FROM pengguna WHERE id = $1', [req.pengguna.id]);
    if (!(await cocokSandi(d.lama, akun!.kata_sandi))) throw new Gagal(422, 'Kata sandi lama salah');
    await kolam.query('UPDATE pengguna SET kata_sandi = $2 WHERE id = $1', [req.pengguna.id, await hashSandi(d.baru)]);
    await kolam.query('DELETE FROM sesi WHERE pengguna_id = $1 AND token_hash <> $2', [req.pengguna.id, hash(tokenDari(req)!)]);
    return res.code(204).send();
  });
}
