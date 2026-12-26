import type { FastifyInstance } from 'fastify';
import { z } from 'zod';
import { kolam, satu, semua, transaksi, type Db } from '../db.js';
import { Gagal, tidakAda } from '../kesalahan.js';
import { jenisFoto, pastikanFotoAda, simpanFoto } from '../layanan/foto.js';
import { beriTahu } from '../layanan/notifikasi.js';
import { verifikasi } from '../layanan/verifikasi.js';
import { kategoriPangan, type Kategori } from '../pustaka/kategori.js';
import { baca, idParam, teks } from '../pustaka/skema.js';
import { wajibMasuk } from '../sesi.js';
import { alamatUtama } from './alamat.js';

export type BarisPangan = {
  id: number;
  penjual_id: number;
  tujuan: 'jual' | 'donasi';
  nama: string;
  kategori: Kategori;
  berat_gram: number;
  harga: number | null;
  foto: string;
  status: 'draf' | 'aktif' | 'dipesan' | 'selesai' | 'dibatalkan';
  layak: boolean;
  masa_tahan_hari: number;
  rekomendasi_harga: number;
  catatan: string;
  sumber_verifikasi: 'aturan' | 'claude';
  terbit_pada: Date | null;
  kedaluwarsa_pada: Date;
  penjual?: string;
  jarak?: number;
};

export const dataPangan = (p: BarisPangan) => ({
  id: p.id,
  tujuan: p.tujuan,
  nama: p.nama,
  kategori: p.kategori,
  beratGram: p.berat_gram,
  harga: p.harga,
  foto: `/foto/${p.foto}`,
  status: p.status,
  layak: p.layak,
  masaTahanHari: p.masa_tahan_hari,
  rekomendasiHarga: p.rekomendasi_harga,
  catatan: p.catatan,
  sumberVerifikasi: p.sumber_verifikasi,
  terbitPada: p.terbit_pada,
  kedaluwarsaPada: p.kedaluwarsa_pada,
  penjual: p.penjual,
  jarakKm: p.jarak === undefined ? undefined : Math.round(p.jarak * 10) / 10,
});

export const teksBerat = (gram: number) => (gram >= 1000 ? `${String(gram / 1000).replace('.', ',')} kg` : `${gram} g`);

/** Mengunci baris pangan milik penjual sampai transaksi selesai. */
export async function kunciPangan(db: Db, id: number, penjualId: number): Promise<BarisPangan> {
  const p = await satu<BarisPangan>(db, 'SELECT * FROM pangan WHERE id = $1 AND penjual_id = $2 FOR UPDATE', [id, penjualId]);
  if (!p) throw tidakAda('Pangan');
  return p;
}

/** Menarik pangan yang lewat masa tahannya dan memberi tahu penjualnya. */
export async function tarikKedaluwarsa() {
  await transaksi(async (db) => {
    const basi = await semua<BarisPangan>(
      db, `UPDATE pangan SET status = 'dibatalkan' WHERE status = 'aktif' AND kedaluwarsa_pada < now() RETURNING *`);
    for (const p of basi) {
      await beriTahu(db, p.penjual_id, 'batal', 'Masa Tahan Pangan Habis', `${p.nama} ${teksBerat(p.berat_gram)}`, ' ditarik karena melewati masa tahannya');
    }
  });
}

export async function rutePangan(app: FastifyInstance) {
  const penjual = { preHandler: wajibMasuk('penjual') };
  const pembeli = { preHandler: wajibMasuk('pembeli') };

  app.post('/unggahan/:jenis', { preHandler: wajibMasuk() }, async (req, res) => {
    const { jenis } = baca(z.object({ jenis: z.enum(jenisFoto) }), req.params);
    const berkas = await req.file();
    if (!berkas) throw new Gagal(422, 'Foto belum dipilih');
    return res.code(201).send({ foto: await simpanFoto(jenis, await berkas.toBuffer()) });
  });

  // Membuat draf sekaligus memeriksa fotonya.
  app.post('/pangan', { ...penjual, config: { rateLimit: { max: 20, timeWindow: '1 minute' } } }, async (req, res) => {
    const d = baca(
      z.object({
        tujuan: z.enum(['jual', 'donasi']),
        nama: teks('Nama pangan', 60),
        kategori: z.enum(kategoriPangan, { error: 'Pilih kategori pangan' }),
        beratGram: z.number({ error: 'Berat pangan wajib diisi' }).int().min(1, 'Berat pangan wajib diisi').max(1_000_000, 'Berat paling banyak 1.000 kg'),
        foto: z.string(),
      }),
      req.body,
    );
    await pastikanFotoAda('pangan', d.foto);
    const h = await verifikasi(d);
    const p = await satu<BarisPangan>(
      kolam,
      `INSERT INTO pangan (penjual_id, tujuan, nama, kategori, berat_gram, foto, layak, masa_tahan_hari, rekomendasi_harga, catatan, sumber_verifikasi, kedaluwarsa_pada)
       VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, now() + make_interval(days => $8)) RETURNING *`,
      [req.pengguna.id, d.tujuan, d.nama, d.kategori, d.beratGram, d.foto, h.layak, h.masaTahanHari, h.rekomendasiHarga, h.catatan, h.sumber],
    );
    return res.code(201).send(dataPangan(p!));
  });

  app.post('/pangan/:id/terbitkan', penjual, (req) => {
    const { id } = baca(idParam, req.params);
    const d = baca(z.object({ harga: z.number().int().min(500, 'Harga paling sedikit Rp 500').max(100_000_000, 'Harga terlalu tinggi').optional() }), req.body ?? {});
    return transaksi(async (db) => {
      const p = await kunciPangan(db, id, req.pengguna.id);
      if (p.status !== 'draf') throw new Gagal(409, 'Pangan ini sudah diproses');
      if (!p.layak) throw new Gagal(422, 'Pangan tidak layak, jadi tidak bisa disalurkan');
      if (p.kedaluwarsa_pada < new Date()) throw new Gagal(422, 'Masa tahan pangan sudah habis. Periksa ulang panganmu.');
      const harga = p.tujuan === 'jual' ? (d.harga ?? p.rekomendasi_harga) : null;
      const hasil = await satu<BarisPangan>(db, `UPDATE pangan SET status = 'aktif', harga = $2, terbit_pada = now() WHERE id = $1 RETURNING *`, [id, harga]);
      return dataPangan(hasil!);
    });
  });

  // Hanya untuk pangan yang belum ada pembeli/penerimanya. Pesanan dibatalkan lewat /pesanan.
  app.post('/pangan/:id/batalkan', penjual, async (req, res) => {
    const { id } = baca(idParam, req.params);
    await transaksi(async (db) => {
      const p = await kunciPangan(db, id, req.pengguna.id);
      if (p.status !== 'draf' && p.status !== 'aktif') throw new Gagal(409, 'Pangan sudah dipesan atau selesai, jadi tidak bisa dibatalkan di sini');
      await db.query(`UPDATE pangan SET status = 'dibatalkan' WHERE id = $1`, [id]);
    });
    return res.code(204).send();
  });

  app.get('/penjual/pangan', penjual, async (req) => {
    await tarikKedaluwarsa();
    const baris = await semua<BarisPangan & { pesanan_id: number | null; penerima: string | null }>(
      kolam,
      `SELECT p.*, o.id AS pesanan_id,
              CASE WHEN o.status IN ('disiapkan', 'dikirim') THEN COALESCE(b.nama, u.nama)
                   WHEN o.id IS NOT NULL THEN 'Nama Disembunyikan' END AS penerima
       FROM pangan p
       LEFT JOIN pesanan o ON o.pangan_id = p.id AND o.status <> 'dibatalkan'
       LEFT JOIN pengguna u ON u.id = o.pembeli_id
       LEFT JOIN pengajuan_bantuan b ON b.id = o.pengajuan_id
       WHERE p.penjual_id = $1 AND p.status IN ('aktif', 'dipesan', 'selesai')
       ORDER BY COALESCE(o.selesai_pada, o.dibuat_pada, p.terbit_pada) DESC LIMIT 200`,
      [req.pengguna.id],
    );
    return baris.map((p) => ({ ...dataPangan(p), pesananId: p.pesanan_id, penerima: p.penerima }));
  });

  app.get('/penjual/dampak', penjual, async (req) => {
    const d = await satu<{ jual: number; donasi: number }>(
      kolam,
      `SELECT COALESCE(sum(p.berat_gram) FILTER (WHERE p.tujuan = 'jual'), 0) AS jual,
              COALESCE(sum(p.berat_gram) FILTER (WHERE p.tujuan = 'donasi'), 0) AS donasi
       FROM pesanan o JOIN pangan p ON p.id = o.pangan_id
       WHERE o.penjual_id = $1 AND o.status = 'selesai'
         AND (o.selesai_pada AT TIME ZONE 'Asia/Jakarta')::date = (now() AT TIME ZONE 'Asia/Jakarta')::date`,
      [req.pengguna.id],
    );
    return { terjualGram: d!.jual, didonasikanGram: d!.donasi };
  });

  app.get('/pangan', pembeli, async (req) => {
    const d = baca(
      z.object({
        cari: z.string().trim().max(100).default(''),
        kategori: z.enum(kategoriPangan).optional(),
        urut: z.enum(['terdekat', 'terbaru']).default('terdekat'),
        jumlah: z.coerce.number().int().min(1).max(100).default(50),
      }),
      req.query,
    );
    const lokasi = await alamatUtama(kolam, req.pengguna.id);
    if (!lokasi) throw new Gagal(422, 'Pilih lokasimu dulu');
    const baris = await semua<BarisPangan>(
      kolam,
      `SELECT * FROM (
         SELECT p.*, u.nama_usaha AS penjual, jarak_km($1, $2, a.lat, a.lng) AS jarak
         FROM pangan p JOIN pengguna u ON u.id = p.penjual_id JOIN alamat a ON a.pengguna_id = u.id AND a.utama
         WHERE p.tujuan = 'jual' AND p.status = 'aktif' AND p.kedaluwarsa_pada > now()
           AND ($3::text IS NULL OR p.kategori = $3)
           AND ($4 = '' OR strpos(lower(p.nama || ' ' || u.nama_usaha), lower($4)) > 0)
       ) t ORDER BY ${d.urut === 'terdekat' ? 'jarak, terbit_pada DESC' : 'terbit_pada DESC'} LIMIT $5`,
      [lokasi.lat, lokasi.lng, d.kategori ?? null, d.cari, d.jumlah],
    );
    return baris.map(dataPangan);
  });
}
