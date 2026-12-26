import type { FastifyInstance } from 'fastify';
import { z } from 'zod';
import { kolam, satu, semua, transaksi } from '../db.js';
import { Gagal } from '../kesalahan.js';
import { baca, idParam, teks } from '../pustaka/skema.js';
import { wajibMasuk } from '../sesi.js';
import { kunciPesanan } from './pesanan.js';

type Pesan = { id: number; pengirim_id: number; isi: string; dibuat_pada: Date };

export async function rutePesan(app: FastifyInstance) {
  const masuk = { preHandler: wajibMasuk() };
  const data = (p: Pesan, saya: number) => ({ id: p.id, dariSaya: p.pengirim_id === saya, isi: p.isi, dibuatPada: p.dibuat_pada });

  /** [setelah] = id pesan terakhir yang sudah dimiliki aplikasi. */
  app.get('/pesanan/:id/pesan', masuk, async (req) => {
    const { id } = baca(idParam, req.params);
    const { setelah } = baca(z.object({ setelah: z.coerce.number().int().min(0).default(0) }), req.query);
    const o = await transaksi((db) => kunciPesanan(db, id, req.pengguna));
    const baris = await semua<Pesan>(kolam, 'SELECT * FROM pesan WHERE pesanan_id = $1 AND id > $2 ORDER BY id LIMIT 500', [id, setelah]);
    return { berakhir: o.status === 'selesai' || o.status === 'dibatalkan', pesan: baris.map((p) => data(p, req.pengguna.id)) };
  });

  app.post('/pesanan/:id/pesan', { ...masuk, config: { rateLimit: { max: 60, timeWindow: '1 minute' } } }, async (req, res) => {
    const { id } = baca(idParam, req.params);
    const { isi } = baca(z.object({ isi: teks('Pesan', 1000) }), req.body);
    const baru = await transaksi(async (db) => {
      const o = await kunciPesanan(db, id, req.pengguna);
      if (o.status === 'selesai' || o.status === 'dibatalkan') throw new Gagal(409, 'Sesi pesan sudah berakhir');
      return satu<Pesan>(db, 'INSERT INTO pesan (pesanan_id, pengirim_id, isi) VALUES ($1, $2, $3) RETURNING *', [id, req.pengguna.id, isi]);
    });
    return res.code(201).send(data(baru!, req.pengguna.id));
  });

  app.get('/notifikasi', masuk, (req) =>
    semua(kolam, 'SELECT id, jenis, judul, sorotan, isi, dibuat_pada AS "dibuatPada" FROM notifikasi WHERE pengguna_id = $1 ORDER BY id DESC LIMIT 100', [req.pengguna.id]));
}
