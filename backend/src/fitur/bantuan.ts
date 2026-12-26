import type { FastifyInstance } from 'fastify';
import { z } from 'zod';
import { config } from '../config.js';
import { kolam, satu, semua, transaksi } from '../db.js';
import { Gagal } from '../kesalahan.js';
import { pastikanFotoAda } from '../layanan/foto.js';
import { beriTahu } from '../layanan/notifikasi.js';
import { kebutuhanDari, type Kategori } from '../pustaka/kategori.js';
import { baca, idParam, teks } from '../pustaka/skema.js';
import { wajibMasuk } from '../sesi.js';
import { alamatUtama } from './alamat.js';
import { kunciPangan } from './pangan.js';

type Pengajuan = {
  id: number;
  pembeli_id: number;
  nama: string;
  mewakili: string;
  kebutuhan: Kategori[];
  status: 'ditinjau' | 'disetujui' | 'disalurkan' | 'selesai' | 'ditolak';
  boleh_lagi_pada: Date | null;
};
type Calon = Pengajuan & { jarak: number; tunggu_hari: number };

/** 50 untuk kategori yang sesuai, sampai 30 untuk jarak (0-20 km), sampai 20 untuk lama menunggu (0-7 hari). */
export function kecocokan(kategori: Kategori, c: Pick<Calon, 'kebutuhan' | 'jarak' | 'tunggu_hari'>): number {
  const sesuai = c.kebutuhan.includes(kategori) ? 50 : c.kebutuhan.length === 0 ? 40 : 10;
  return Math.round(sesuai + 30 * Math.max(0, 1 - c.jarak / 20) + 20 * Math.min(1, c.tunggu_hari / 7));
}

export async function ruteBantuan(app: FastifyInstance) {
  const penjual = { preHandler: wajibMasuk('penjual') };
  const pembeli = { preHandler: wajibMasuk('pembeli') };

  const terakhir = (pembeliId: number) =>
    satu<Pengajuan>(
      kolam,
      `SELECT *, selesai_pada + make_interval(secs => $2) AS boleh_lagi_pada FROM pengajuan_bantuan WHERE pembeli_id = $1 ORDER BY id DESC LIMIT 1`,
      [pembeliId, config.BANTUAN_JEDA_JAM * 3600],
    );

  const dataPengajuan = (p: Pengajuan | undefined) => ({
    status: p?.status ?? 'belum_ada',
    bolehLagiPada: p?.status === 'selesai' ? p.boleh_lagi_pada : null,
  });

  app.get('/bantuan', pembeli, async (req) => dataPengajuan(await terakhir(req.pengguna.id)));

  app.post('/bantuan', pembeli, async (req, res) => {
    const d = baca(
      z.object({ nama: teks('Nama', 60), mewakili: z.enum(['Individu', 'Yayasan', 'Kelompok']), alasan: teks('Alasan', 1000), bukti: z.string() }),
      req.body,
    );
    await pastikanFotoAda('bukti', d.bukti);
    const lama = await terakhir(req.pengguna.id);
    if (lama?.status === 'selesai' && lama.boleh_lagi_pada! > new Date()) {
      throw new Gagal(409, 'Kamu baru saja menerima bantuan. Coba ajukan lagi dalam 1-3 hari.');
    }
    const baru = await satu<Pengajuan>(
      kolam,
      `INSERT INTO pengajuan_bantuan (pembeli_id, nama, mewakili, alasan, kebutuhan, bukti, status) VALUES ($1, $2, $3, $4, $5, $6, $7)
       ON CONFLICT DO NOTHING RETURNING *`,
      [req.pengguna.id, d.nama, d.mewakili, d.alasan, kebutuhanDari(d.alasan), d.bukti, config.BANTUAN_OTOMATIS ? 'disetujui' : 'ditinjau'],
    );
    if (!baru) throw new Gagal(409, 'Pengajuan bantuanmu masih berjalan');
    return res.code(201).send(dataPengajuan(baru));
  });

  // Alasan, bukti, alamat, dan nomor HP pemohon sengaja tidak dikirim ke penjual.
  app.get('/pangan/:id/penerima', penjual, async (req) => {
    const { id } = baca(idParam, req.params);
    const { urut } = baca(z.object({ urut: z.enum(['terdekat', 'membutuhkan']).default('terdekat') }), req.query);
    const p = await transaksi((db) => kunciPangan(db, id, req.pengguna.id));
    if (p.tujuan !== 'donasi' || p.status !== 'aktif') throw new Gagal(409, 'Donasi ini sudah tidak menunggu penerima');
    const asal = (await alamatUtama(kolam, req.pengguna.id))!;
    const calon = await semua<Calon>(
      kolam,
      `SELECT * FROM (
         SELECT b.*, jarak_km($1, $2, a.lat, a.lng) AS jarak, extract(epoch FROM now() - b.dibuat_pada)::float8 / 86400 AS tunggu_hari
         FROM pengajuan_bantuan b JOIN alamat a ON a.pengguna_id = b.pembeli_id AND a.utama WHERE b.status = 'disetujui'
       ) t ORDER BY ${urut === 'terdekat' ? 'jarak' : 'dibuat_pada'} LIMIT 50`,
      [asal.lat, asal.lng],
    );
    return calon.map((c) => ({
      id: c.id,
      jenis: c.mewakili,
      nama: c.nama,
      kebutuhan: c.kebutuhan,
      jarakKm: Math.round(c.jarak * 10) / 10,
      cocok: kecocokan(p.kategori, c),
    }));
  });

  app.post('/pangan/:id/salurkan', penjual, async (req, res) => {
    const { id } = baca(idParam, req.params);
    const d = baca(z.object({ pengajuanId: z.number().int().positive() }), req.body);
    const pesananId = await transaksi(async (db) => {
      const p = await kunciPangan(db, id, req.pengguna.id);
      if (p.tujuan !== 'donasi' || p.status !== 'aktif' || p.kedaluwarsa_pada < new Date()) throw new Gagal(409, 'Donasi ini sudah tidak tersedia');
      const b = await satu<Pengajuan>(db, `SELECT * FROM pengajuan_bantuan WHERE id = $1 AND status = 'disetujui' FOR UPDATE`, [d.pengajuanId]);
      if (!b) throw new Gagal(409, 'Penerima ini baru saja mendapat bantuan. Pilih penerima lain.');
      const tujuan = (await alamatUtama(db, b.pembeli_id))!;
      const asal = (await alamatUtama(db, req.pengguna.id))!;
      const o = await satu<{ id: number }>(
        db,
        `INSERT INTO pesanan (jenis, pangan_id, penjual_id, pembeli_id, pengajuan_id, pengiriman, harga, ongkir, alamat_tujuan, lat, lng, jarak_km)
         VALUES ('bantuan', $1, $2, $3, $4, 'antar', 0, 0, $5, $6, $7, jarak_km($8, $9, $6, $7)) RETURNING id`,
        [p.id, req.pengguna.id, b.pembeli_id, b.id, [tujuan.alamat, tujuan.detail].filter(Boolean).join(' - '), tujuan.lat, tujuan.lng, asal.lat, asal.lng],
      );
      await db.query(`UPDATE pangan SET status = 'dipesan' WHERE id = $1`, [p.id]);
      await db.query(`UPDATE pengajuan_bantuan SET status = 'disalurkan' WHERE id = $1`, [b.id]);
      await beriTahu(db, b.pembeli_id, 'bantuan', 'Bantuan Pangan Ditemukan', p.nama, ` dari ${req.pengguna.nama_usaha} sedang disiapkan untukmu`);
      return o!.id;
    });
    return res.code(201).send({ pesananId });
  });
}
