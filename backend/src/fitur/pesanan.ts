import type { FastifyInstance } from 'fastify';
import { z } from 'zod';
import { kolam, satu, semua, transaksi, type Db } from '../db.js';
import { Gagal, tidakAda } from '../kesalahan.js';
import { beriTahu } from '../layanan/notifikasi.js';
import { ruteJalan, type Titik } from '../layanan/peta.js';
import { baca, idParam } from '../pustaka/skema.js';
import { wajibMasuk, type Pengguna } from '../sesi.js';
import { alamatUtama } from './alamat.js';
import { dataPangan, teksBerat, type BarisPangan } from './pangan.js';

export const kurir = ['Shopee Express', 'Gosend', 'Grab Express'] as const;
/** Ongkir tetap sampai kurir sungguhan tersambung. */
export const ONGKIR = 9000;

type StatusPesanan = 'disiapkan' | 'dikirim' | 'selesai' | 'dibatalkan';
export type BarisPesanan = {
  id: number;
  jenis: 'pembelian' | 'bantuan';
  pangan_id: number;
  penjual_id: number;
  pembeli_id: number;
  pengajuan_id: number | null;
  pengiriman: 'ambil' | 'antar';
  kurir: string | null;
  harga: number;
  ongkir: number;
  metode_bayar: 'tunai' | 'qris' | 'transfer' | null;
  alamat_tujuan: string;
  lat: number;
  lng: number;
  jarak_km: number;
  status: StatusPesanan;
  dibuat_pada: Date;
  dikirim_pada: Date | null;
  estimasi_tiba: Date | null;
  selesai_pada: Date | null;
};

type BarisLengkap = BarisPesanan & {
  pangan: BarisPangan;
  nama_penjual: string;
  hp_penjual: string;
  alamat_penjual: string;
  lat_penjual: number;
  lng_penjual: number;
  nama_pembeli: string;
  hp_pembeli: string;
};

const lengkap = `
  SELECT o.*, row_to_json(p) AS pangan,
         j.nama_usaha AS nama_penjual, j.no_hp AS hp_penjual,
         a.alamat AS alamat_penjual, a.lat AS lat_penjual, a.lng AS lng_penjual,
         COALESCE(g.nama, b.nama) AS nama_pembeli, b.no_hp AS hp_pembeli
  FROM pesanan o
  JOIN pangan p ON p.id = o.pangan_id
  JOIN pengguna j ON j.id = o.penjual_id
  JOIN alamat a ON a.pengguna_id = j.id AND a.utama
  JOIN pengguna b ON b.id = o.pembeli_id
  LEFT JOIN pengajuan_bantuan g ON g.id = o.pengajuan_id`;

/** Data pembeli disembunyikan dari penjual setelah pesanan tidak berjalan lagi. */
function dataPesanan(o: BarisLengkap, untuk: Pengguna) {
  const berjalan = o.status === 'disiapkan' || o.status === 'dikirim';
  const sayaPenjual = untuk.id === o.penjual_id;
  const bolehLihatPembeli = !sayaPenjual || berjalan;
  const bolehLihatAlamat = !sayaPenjual || (berjalan && o.pengiriman === 'antar');
  return {
    id: o.id,
    jenis: o.jenis,
    status: o.status,
    pangan: { ...dataPangan(o.pangan), penjual: o.nama_penjual, jarakKm: Math.round(o.jarak_km * 10) / 10 },
    pengiriman: o.pengiriman,
    kurir: o.kurir,
    harga: o.harga,
    ongkir: o.ongkir,
    total: o.harga + o.ongkir,
    metodeBayar: o.metode_bayar,
    penjual: { nama: o.nama_penjual, alamat: o.alamat_penjual, lat: o.lat_penjual, lng: o.lng_penjual, noHp: sayaPenjual || !berjalan ? null : `+${o.hp_penjual}` },
    pembeli: {
      nama: bolehLihatPembeli ? o.nama_pembeli : null,
      alamat: bolehLihatAlamat ? o.alamat_tujuan : null,
      lat: bolehLihatAlamat ? o.lat : null,
      lng: bolehLihatAlamat ? o.lng : null,
      noHp: sayaPenjual && berjalan ? `+${o.hp_pembeli}` : null,
    },
    jarakKm: Math.round(o.jarak_km * 10) / 10,
    dibuatPada: o.dibuat_pada,
    dikirimPada: o.dikirim_pada,
    estimasiTiba: o.estimasi_tiba,
    selesaiPada: o.selesai_pada,
  };
}

async function ambilPesanan(db: Db, id: number, pengguna: Pengguna) {
  const o = await satu<BarisLengkap>(db, `${lengkap} WHERE o.id = $1 AND $2 IN (o.penjual_id, o.pembeli_id)`, [id, pengguna.id]);
  if (!o) throw tidakAda('Pesanan');
  return dataPesanan(o, pengguna);
}

export async function kunciPesanan(db: Db, id: number, pengguna: Pengguna): Promise<BarisPesanan> {
  const o = await satu<BarisPesanan>(db, 'SELECT * FROM pesanan WHERE id = $1 AND $2 IN (penjual_id, pembeli_id) FOR UPDATE', [id, pengguna.id]);
  if (!o) throw tidakAda('Pesanan');
  return o;
}

const sebutan = async (db: Db, panganId: number) => {
  const p = (await satu<BarisPangan>(db, 'SELECT * FROM pangan WHERE id = $1', [panganId]))!;
  return `${p.nama} ${teksBerat(p.berat_gram)}`;
};

export async function rutePesanan(app: FastifyInstance) {
  const masuk = { preHandler: wajibMasuk() };
  const pembeli = { preHandler: wajibMasuk('pembeli') };
  const penjual = { preHandler: wajibMasuk('penjual') };

  app.post('/pesanan', pembeli, async (req, res) => {
    const d = baca(
      z.discriminatedUnion('pengiriman', [
        z.object({ pengiriman: z.literal('ambil') }),
        z.object({ pengiriman: z.literal('antar'), kurir: z.enum(kurir, { error: 'Pilih kurir pengantaran' }) }),
      ], { error: 'Pilih opsi pengiriman' }).and(
        z.object({
          panganId: z.number().int().positive(),
          metodeBayar: z.enum(['tunai', 'qris', 'transfer'], { error: 'Pilih metode pembayaran' }),
          // Total yang dilihat pembeli; ditolak bila harga berubah.
          total: z.number().int(),
        }),
      ),
      req.body,
    );
    const id = await transaksi(async (db) => {
      const p = await satu<BarisPangan>(db, 'SELECT * FROM pangan WHERE id = $1 FOR UPDATE', [d.panganId]);
      if (!p || p.tujuan !== 'jual' || p.status !== 'aktif' || p.kedaluwarsa_pada < new Date()) {
        throw new Gagal(409, 'Pangan ini sudah tidak tersedia');
      }
      const tujuan = await alamatUtama(db, req.pengguna.id);
      if (!tujuan) throw new Gagal(422, 'Pilih lokasimu dulu');
      const asal = (await alamatUtama(db, p.penjual_id))!;
      const ongkir = d.pengiriman === 'antar' ? ONGKIR : 0;
      if (d.total !== p.harga! + ongkir) throw new Gagal(409, 'Harga berubah. Periksa kembali pesananmu.');
      const o = await satu<{ id: number }>(
        db,
        `INSERT INTO pesanan (jenis, pangan_id, penjual_id, pembeli_id, pengiriman, kurir, harga, ongkir, metode_bayar, alamat_tujuan, lat, lng, jarak_km)
         VALUES ('pembelian', $1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, jarak_km($12, $13, $10, $11)) RETURNING id`,
        [p.id, p.penjual_id, req.pengguna.id, d.pengiriman, d.pengiriman === 'antar' ? d.kurir : null, p.harga, ongkir, d.metodeBayar,
          [tujuan.alamat, tujuan.detail].filter(Boolean).join(' - '), tujuan.lat, tujuan.lng, asal.lat, asal.lng],
      );
      await db.query(`UPDATE pangan SET status = 'dipesan' WHERE id = $1`, [p.id]);
      await beriTahu(db, p.penjual_id, 'terjual', 'Ada Pesanan Baru', `${p.nama} ${teksBerat(p.berat_gram)}`, ' dipesan dan siap kamu proses');
      return o!.id;
    });
    return res.code(201).send(await ambilPesanan(kolam, id, req.pengguna));
  });

  app.get('/pesanan', pembeli, async (req) => {
    const d = baca(z.object({ jenis: z.enum(['pembelian', 'bantuan']) }), req.query);
    const baris = await semua<BarisLengkap>(
      kolam, `${lengkap} WHERE o.pembeli_id = $1 AND o.jenis = $2 AND o.status <> 'dibatalkan' ORDER BY o.id DESC LIMIT 200`, [req.pengguna.id, d.jenis]);
    return baris.map((o) => dataPesanan(o, req.pengguna));
  });

  app.get('/pesanan/:id', masuk, (req) => ambilPesanan(kolam, baca(idParam, req.params).id, req.pengguna));

  // Alamat yang disembunyikan dari penjual juga tidak bisa ditebak lewat rutenya.
  app.get('/pesanan/:id/rute', masuk, async (req) => {
    const o = await ambilPesanan(kolam, baca(idParam, req.params).id, req.pengguna);
    if (o.pembeli.lat === null || o.pembeli.lng === null) throw tidakAda('Rute');
    const toko: Titik = [o.penjual.lat, o.penjual.lng], pembeli: Titik = [o.pembeli.lat, o.pembeli.lng];
    return { titik: await (o.pengiriman === 'antar' ? ruteJalan(toko, pembeli) : ruteJalan(pembeli, toko)) };
  });

  /** Penjual: disiapkan -> dikirim / siap diambil. */
  app.post('/pesanan/:id/kirim', penjual, async (req) => {
    const { id } = baca(idParam, req.params);
    await transaksi(async (db) => {
      const o = await kunciPesanan(db, id, req.pengguna);
      if (o.status !== 'disiapkan') throw new Gagal(409, 'Status pesanan sudah berubah');
      // Perkiraan: 10 menit persiapan ditambah 3 menit per km.
      await db.query(
        `UPDATE pesanan SET status = 'dikirim', dikirim_pada = now(),
           estimasi_tiba = CASE WHEN pengiriman = 'antar' THEN now() + make_interval(mins => 10 + ceil(jarak_km * 3)::int) END WHERE id = $1`, [id]);
      const nama = await sebutan(db, o.pangan_id);
      if (o.pengiriman === 'antar') await beriTahu(db, o.pembeli_id, 'diantar', 'Pesanan Sedang Diantar', nama, ' sedang dalam perjalanan menuju lokasimu');
      else await beriTahu(db, o.pembeli_id, 'siap', 'Pangan Siap Diambil', nama, ` sudah siap diambil di ${req.pengguna.nama_usaha}`);
    });
    return ambilPesanan(kolam, id, req.pengguna);
  });

  /** dikirim -> selesai. Penjual hanya boleh menyelesaikan pesanan yang diambil langsung. */
  app.post('/pesanan/:id/selesai', masuk, async (req) => {
    const { id } = baca(idParam, req.params);
    await transaksi(async (db) => {
      const o = await kunciPesanan(db, id, req.pengguna);
      const sayaPenjual = o.penjual_id === req.pengguna.id;
      if (o.status !== 'dikirim') throw new Gagal(409, 'Pesanan belum bisa diselesaikan');
      if (sayaPenjual && o.pengiriman === 'antar') throw new Gagal(403, 'Menunggu konfirmasi dari penerima');
      await db.query(`UPDATE pesanan SET status = 'selesai', selesai_pada = now() WHERE id = $1`, [id]);
      await db.query(`UPDATE pangan SET status = 'selesai' WHERE id = $1`, [o.pangan_id]);
      if (o.pengajuan_id) await db.query(`UPDATE pengajuan_bantuan SET status = 'selesai', selesai_pada = now() WHERE id = $1`, [o.pengajuan_id]);
      const nama = await sebutan(db, o.pangan_id);
      if (sayaPenjual) await beriTahu(db, o.pembeli_id, 'diterima', 'Pesanan Selesai', nama, ' telah kamu ambil');
      else await beriTahu(db, o.penjual_id, 'diterima', 'Pangan Sudah Diterima', nama, ' telah diterima');
    });
    return ambilPesanan(kolam, id, req.pengguna);
  });

  /** Hanya selama masih disiapkan; pangannya ikut ditarik. */
  app.post('/pesanan/:id/batalkan', penjual, async (req, res) => {
    const { id } = baca(idParam, req.params);
    await transaksi(async (db) => {
      const o = await kunciPesanan(db, id, req.pengguna);
      if (o.status !== 'disiapkan') throw new Gagal(409, 'Pesanan sudah dikirim atau selesai, jadi tidak bisa dibatalkan');
      await db.query(`UPDATE pesanan SET status = 'dibatalkan' WHERE id = $1`, [id]);
      await db.query(`UPDATE pangan SET status = 'dibatalkan' WHERE id = $1`, [o.pangan_id]);
      // Penerima kembali ke antrean supaya bisa dipilih penjual lain.
      if (o.pengajuan_id) await db.query(`UPDATE pengajuan_bantuan SET status = 'disetujui' WHERE id = $1`, [o.pengajuan_id]);
      await beriTahu(db, o.pembeli_id, 'batal', o.jenis === 'bantuan' ? 'Bantuan Dibatalkan' : 'Pesanan Dibatalkan', await sebutan(db, o.pangan_id), ' dibatalkan oleh penjual');
    });
    return res.code(204).send();
  });
}
