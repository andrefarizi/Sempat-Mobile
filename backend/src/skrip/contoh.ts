// Mengisi data contoh untuk uji coba di laptop. Hanya untuk development.
import { readFile } from 'node:fs/promises';
import { produksi } from '../config.js';
import { kolam, satu, transaksi } from '../db.js';
import { simpanFoto, siapkanFolder } from '../layanan/foto.js';
import { denganAturan } from '../layanan/verifikasi.js';
import type { Kategori } from '../pustaka/kategori.js';
import { hashSandi } from '../pustaka/sandi.js';

if (produksi) throw new Error('Data contoh tidak boleh dipakai di produksi');

/** Kata sandi semua akun contoh. */
const KATA_SANDI = 'contoh-sempat';

type Akun = { nama: string; noHp: string; usaha?: string; alamat: string; lat: number; lng: number };
const penjual: Akun[] = [
  { nama: 'Zahran', noHp: '6281200000001', usaha: 'Zahran Bakery', alamat: 'Jl. Setia Budi, Medan, Sumatera Utara', lat: 3.5721, lng: 98.6336 },
  { nama: 'Fitri', noHp: '6281200000002', usaha: 'Fitri Sayur', alamat: 'Jl. Jamin Ginting, Medan, Sumatera Utara', lat: 3.5466, lng: 98.6577 },
  { nama: 'Raja', noHp: '6281200000003', usaha: 'Raja Ayam', alamat: 'Jl. Gatot Subroto, Medan, Sumatera Utara', lat: 3.5925, lng: 98.6489 },
];
const pembeli: Akun[] = [
  { nama: 'Arief', noHp: '6281200000011', alamat: 'Jl. Dr. Mansyur, Medan, Sumatera Utara', lat: 3.5659, lng: 98.6559 },
  { nama: 'Dewi', noHp: '6281200000012', alamat: 'Jl. Iskandar Muda, Medan, Sumatera Utara', lat: 3.5808, lng: 98.6625 },
];
const pangan: [number, string, Kategori, number, number, string][] = [
  [0, 'Roti Enak', 'roti_kue', 250, 15_000, 'roti_enak'],
  [0, 'Roti Reagan', 'roti_kue', 250, 15_000, 'roti_reagan'],
  [0, 'Roti Majapahit', 'roti_kue', 250, 25_000, 'sourdough'],
  [1, 'Sayur Segar', 'sayur_buah', 2000, 20_000, 'sayur'],
  [2, 'Ayam Penyet', 'siap_saji', 300, 12_000, 'ayam_penyet'],
  [2, 'Ikan Nila', 'pokok', 2000, 50_000, 'ikan_nila'],
];

await siapkanFolder();
const sandi = await hashSandi(KATA_SANDI);
const hasil = await transaksi(async (db) => {
  const tambah = async (a: Akun) => {
    const baru = await satu<{ id: number }>(
      db,
      `INSERT INTO pengguna (peran, nama, no_hp, kata_sandi, nama_usaha, kategori_usaha) VALUES ($1, $2, $3, $4, $5, $6)
       ON CONFLICT (no_hp) DO NOTHING RETURNING id`,
      [a.usaha ? 'penjual' : 'pembeli', a.nama, a.noHp, sandi, a.usaha ?? null, a.usaha ? 'Pedagang Pangan' : null],
    );
    if (!baru) return (await satu<{ id: number }>(db, 'SELECT id FROM pengguna WHERE no_hp = $1', [a.noHp]))!.id;
    await db.query('INSERT INTO alamat (pengguna_id, alamat, lat, lng, utama) VALUES ($1, $2, $3, $4, true)', [baru.id, a.alamat, a.lat, a.lng]);
    return baru.id;
  };
  const idPenjual: number[] = [];
  for (const a of penjual) idPenjual.push(await tambah(a));
  for (const a of pembeli) await tambah(a);

  let jumlah = 0;
  for (const [siapa, nama, kategori, berat, harga, berkas] of pangan) {
    const ada = await satu(db, `SELECT 1 FROM pangan WHERE penjual_id = $1 AND nama = $2 AND status = 'aktif'`, [idPenjual[siapa], nama]);
    if (ada) continue;
    const foto = await simpanFoto('pangan', await readFile(new URL(`../../../assets/images/foods/${berkas}.jpg`, import.meta.url)));
    const h = denganAturan({ nama, kategori, beratGram: berat, foto });
    await db.query(
      `INSERT INTO pangan (penjual_id, tujuan, nama, kategori, berat_gram, harga, foto, status, layak, masa_tahan_hari, rekomendasi_harga, catatan, sumber_verifikasi, terbit_pada, kedaluwarsa_pada)
       VALUES ($1, 'jual', $2, $3, $4, $5, $6, 'aktif', true, $7, $8, $9, 'aturan', now(), now() + make_interval(days => $7))`,
      [idPenjual[siapa], nama, kategori, berat, harga, foto, h.masaTahanHari, h.rekomendasiHarga, h.catatan],
    );
    jumlah++;
  }
  return jumlah;
});
console.log(`Data contoh siap: ${penjual.length} penjual, ${pembeli.length} pembeli, ${hasil} pangan baru.`);
console.log('Nomor dan kata sandi akun contoh ada di src/skrip/contoh.ts');
await kolam.end();
