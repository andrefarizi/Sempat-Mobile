import pg from 'pg';
import { config } from './config.js';

// bigint (id) cukup aman dibaca sebagai number.
pg.types.setTypeParser(pg.types.builtins.INT8, Number);

export const kolam = new pg.Pool({ connectionString: config.DATABASE_URL, max: 10 });

export type Db = Pick<pg.PoolClient, 'query'>;

export async function semua<T extends pg.QueryResultRow>(db: Db, sql: string, isi: unknown[] = []): Promise<T[]> {
  return (await db.query<T>(sql, isi)).rows;
}

export async function satu<T extends pg.QueryResultRow>(db: Db, sql: string, isi: unknown[] = []): Promise<T | undefined> {
  return (await db.query<T>(sql, isi)).rows[0];
}

/** Menjalankan [kerja] dalam satu transaksi; dibatalkan semua bila ada yang gagal. */
export async function transaksi<T>(kerja: (db: Db) => Promise<T>): Promise<T> {
  const klien = await kolam.connect();
  try {
    await klien.query('BEGIN');
    const hasil = await kerja(klien);
    await klien.query('COMMIT');
    return hasil;
  } catch (e) {
    await klien.query('ROLLBACK');
    throw e;
  } finally {
    klien.release();
  }
}
