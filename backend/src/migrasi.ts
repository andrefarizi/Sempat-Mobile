import { readdir, readFile } from 'node:fs/promises';
import { transaksi } from './db.js';

const folder = new URL('../migrasi/', import.meta.url);

/** Menjalankan berkas SQL di folder migrasi yang belum pernah dijalankan. */
export async function jalankanMigrasi(): Promise<string[]> {
  return transaksi(async (db) => {
    await db.query('SELECT pg_advisory_xact_lock(727001)');
    await db.query('CREATE TABLE IF NOT EXISTS migrasi (nama text PRIMARY KEY, pada timestamptz NOT NULL DEFAULT now())');
    const sudah = new Set((await db.query<{ nama: string }>('SELECT nama FROM migrasi')).rows.map((r) => r.nama));
    const baru = (await readdir(folder)).filter((f) => f.endsWith('.sql') && !sudah.has(f)).sort();
    for (const nama of baru) {
      await db.query(await readFile(new URL(nama, folder), 'utf8'));
      await db.query('INSERT INTO migrasi (nama) VALUES ($1)', [nama]);
    }
    return baru;
  });
}
