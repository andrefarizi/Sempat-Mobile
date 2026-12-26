// Meninjau pengajuan bantuan:
//   npm run bantuan                  -> daftar yang menunggu
//   npm run bantuan -- setujui 12
//   npm run bantuan -- tolak 12
import { join } from 'node:path';
import { kolam, satu, semua, transaksi } from '../db.js';
import { folderFoto } from '../layanan/foto.js';
import { beriTahu } from '../layanan/notifikasi.js';

const [aksi, id] = process.argv.slice(2);
if (!aksi) {
  const baris = await semua<{ id: number; nama: string; mewakili: string; alasan: string; bukti: string }>(
    kolam, `SELECT id, nama, mewakili, alasan, bukti FROM pengajuan_bantuan WHERE status = 'ditinjau' ORDER BY id`);
  for (const b of baris) console.log(`#${b.id} ${b.nama} (${b.mewakili})\n  ${b.alasan}\n  Bukti: ${join(folderFoto('bukti'), b.bukti)}\n`);
  console.log(`${baris.length} pengajuan menunggu ditinjau`);
} else if ((aksi === 'setujui' || aksi === 'tolak') && Number.isInteger(Number(id))) {
  const setuju = aksi === 'setujui';
  await transaksi(async (db) => {
    const b = await satu<{ pembeli_id: number }>(
      db, `UPDATE pengajuan_bantuan SET status = $2 WHERE id = $1 AND status = 'ditinjau' RETURNING pembeli_id`, [Number(id), setuju ? 'disetujui' : 'ditolak']);
    if (!b) throw new Error(`Pengajuan #${id} tidak ada atau sudah ditinjau`);
    await beriTahu(db, b.pembeli_id, setuju ? 'bantuan' : 'batal', setuju ? 'Pengajuan Disetujui' : 'Pengajuan Belum Disetujui', '',
      setuju ? 'Kami akan memberi tahu saat ada pangan yang sesuai' : 'Lengkapi alasan dan bukti, lalu ajukan kembali');
  });
  console.log(`Pengajuan #${id} ${setuju ? 'disetujui' : 'ditolak'}`);
} else {
  console.error('Pakai: npm run bantuan -- [setujui|tolak] <nomor>');
  process.exitCode = 1;
}
await kolam.end();
