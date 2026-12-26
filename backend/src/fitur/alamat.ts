import type { FastifyInstance } from 'fastify';
import { z } from 'zod';
import { kolam, satu, semua, transaksi, type Db } from '../db.js';
import { Gagal, tidakAda } from '../kesalahan.js';
import { alamatDari, cariAlamat } from '../layanan/peta.js';
import { alamat as skemaAlamat, baca, idParam } from '../pustaka/skema.js';
import { wajibMasuk } from '../sesi.js';

export type Alamat = { id: number; alamat: string; detail: string; lat: number; lng: number; utama: boolean };
const kolom = 'id, alamat, detail, lat, lng, utama';
const MAKS_ALAMAT = 20;

export const alamatUtama = (db: Db, penggunaId: number) =>
  satu<Alamat>(db, `SELECT ${kolom} FROM alamat WHERE pengguna_id = $1 AND utama`, [penggunaId]);

export async function tambahAlamat(db: Db, penggunaId: number, a: z.output<typeof skemaAlamat>, utama: boolean): Promise<Alamat> {
  if (utama) await db.query('UPDATE alamat SET utama = false WHERE pengguna_id = $1 AND utama', [penggunaId]);
  return (await satu<Alamat>(
    db,
    `INSERT INTO alamat (pengguna_id, alamat, detail, lat, lng, utama) VALUES ($1, $2, $3, $4, $5, $6) RETURNING ${kolom}`,
    [penggunaId, a.alamat, a.detail, a.lat, a.lng, utama],
  ))!;
}

export async function ruteAlamat(app: FastifyInstance) {
  const masuk = { preHandler: wajibMasuk() };

  app.get('/alamat', masuk, (req) =>
    semua<Alamat>(kolam, `SELECT ${kolom} FROM alamat WHERE pengguna_id = $1 ORDER BY utama DESC, id DESC`, [req.pengguna.id]));

  // Alamat baru langsung menjadi alamat utama.
  app.post('/alamat', masuk, async (req, res) => {
    const d = baca(skemaAlamat, req.body);
    const baru = await transaksi(async (db) => {
      await db.query('SELECT 1 FROM pengguna WHERE id = $1 FOR UPDATE', [req.pengguna.id]);
      const { jumlah } = (await satu<{ jumlah: number }>(db, 'SELECT count(*) AS jumlah FROM alamat WHERE pengguna_id = $1', [req.pengguna.id]))!;
      if (jumlah >= MAKS_ALAMAT) throw new Gagal(422, `Paling banyak ${MAKS_ALAMAT} alamat`);
      return tambahAlamat(db, req.pengguna.id, d, true);
    });
    return res.code(201).send(baru);
  });

  app.put('/alamat/:id/utama', masuk, (req) => {
    const { id } = baca(idParam, req.params);
    return transaksi(async (db) => {
      await db.query('SELECT 1 FROM pengguna WHERE id = $1 FOR UPDATE', [req.pengguna.id]);
      await db.query('UPDATE alamat SET utama = false WHERE pengguna_id = $1 AND utama AND id <> $2', [req.pengguna.id, id]);
      const hasil = await satu<Alamat>(db, `UPDATE alamat SET utama = true WHERE id = $1 AND pengguna_id = $2 RETURNING ${kolom}`, [id, req.pengguna.id]);
      if (!hasil) throw tidakAda('Alamat');
      return hasil;
    });
  });

  // Dipakai juga saat mendaftar, jadi tidak perlu masuk.
  const batas = { config: { rateLimit: { max: 30, timeWindow: '1 minute' } } };
  app.get('/peta/cari', batas, (req) => cariAlamat(baca(z.object({ q: z.string().trim().min(3, 'Ketik minimal 3 huruf').max(200) }), req.query).q));
  app.get('/peta/titik', batas, (req) => {
    const { lat, lng } = baca(z.object({ lat: z.coerce.number().min(-90).max(90), lng: z.coerce.number().min(-180).max(180) }), req.query);
    return alamatDari(lat, lng);
  });
}
