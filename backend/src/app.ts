import multipart from '@fastify/multipart';
import rateLimit from '@fastify/rate-limit';
import statis from '@fastify/static';
import Fastify, { type FastifyError } from 'fastify';
import { config } from './config.js';
import { kolam } from './db.js';
import { ruteAkun } from './fitur/akun.js';
import { ruteAlamat } from './fitur/alamat.js';
import { ruteBantuan } from './fitur/bantuan.js';
import { rutePangan } from './fitur/pangan.js';
import { rutePesan } from './fitur/pesan.js';
import { rutePesanan } from './fitur/pesanan.js';
import { Gagal } from './kesalahan.js';
import { folderFoto, siapkanFolder } from './layanan/foto.js';

export async function buatApp() {
  await siapkanFolder();
  const app = Fastify({ logger: config.NODE_ENV === 'production', bodyLimit: 100_000 });

  app.setErrorHandler((e: FastifyError | Gagal, _req, res) => {
    if (e instanceof Gagal) return res.code(e.status).send({ pesan: e.message });
    if (e.statusCode === 413) return res.code(413).send({ pesan: 'Foto terlalu besar. Paling besar 5 MB.' });
    if (e.statusCode === 429) return res.code(429).send({ pesan: 'Terlalu banyak percobaan. Coba lagi sebentar lagi.' });
    if (e.statusCode && e.statusCode < 500) return res.code(e.statusCode).send({ pesan: 'Permintaan tidak valid' });
    console.error(e);
    return res.code(500).send({ pesan: 'Terjadi gangguan di server. Coba lagi sebentar lagi.' });
  });
  app.setNotFoundHandler((_req, res) => res.code(404).send({ pesan: 'Tidak ditemukan' }));

  await app.register(rateLimit, { max: 300, timeWindow: '1 minute', enableDraftSpec: false });
  await app.register(multipart, { limits: { fileSize: 5 * 1024 * 1024, files: 1, fields: 0 } });
  // Hanya foto pangan yang terbuka. Bukti bantuan tidak pernah disajikan lewat web.
  await app.register(statis, { root: folderFoto('pangan'), prefix: '/foto/', immutable: true, maxAge: '30d' });

  app.get('/sehat', async () => {
    await kolam.query('SELECT 1');
    return { ok: true };
  });
  for (const rute of [ruteAkun, ruteAlamat, rutePangan, rutePesanan, ruteBantuan, rutePesan]) await app.register(rute);
  return app;
}
