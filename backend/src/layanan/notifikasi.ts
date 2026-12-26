import type { Db } from '../db.js';

export type JenisNotifikasi = 'terjual' | 'donasi' | 'diterima' | 'siap' | 'bantuan' | 'diantar' | 'batal';

/** [sorotan] ditampilkan berwarna di depan [isi]. */
export async function beriTahu(db: Db, penggunaId: number, jenis: JenisNotifikasi, judul: string, sorotan: string, isi: string) {
  await db.query('INSERT INTO notifikasi (pengguna_id, jenis, judul, sorotan, isi) VALUES ($1, $2, $3, $4, $5)', [
    penggunaId, jenis, judul, sorotan, isi,
  ]);
}
