// Membuat database bila belum ada, lalu menjalankan migrasi. Aman dijalankan berulang kali.
import pg from 'pg';
import { config } from '../config.js';

const url = new URL(config.DATABASE_URL);
const nama = decodeURIComponent(url.pathname.slice(1));
url.pathname = '/postgres';
const admin = new pg.Client({ connectionString: url.toString() });
await admin.connect();
const ada = await admin.query('SELECT 1 FROM pg_database WHERE datname = $1', [nama]);
if (ada.rowCount === 0) {
  await admin.query(`CREATE DATABASE ${pg.escapeIdentifier(nama)}`);
  console.log(`Database "${nama}" dibuat`);
}
await admin.end();

const { jalankanMigrasi } = await import('../migrasi.js');
const { kolam } = await import('../db.js');
const baru = await jalankanMigrasi();
console.log(baru.length ? `Migrasi dijalankan: ${baru.join(', ')}` : 'Database sudah terbaru');
await kolam.end();
