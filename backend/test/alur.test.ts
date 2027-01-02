import './persiapan.js';
import assert from 'node:assert/strict';
import { createServer } from 'node:http';
import { after, before, test } from 'node:test';
import type { FastifyInstance } from 'fastify';
import pg from 'pg';

const { config } = await import('../src/config.js');
const { kolam } = await import('../src/db.js');

const SANDI = 'sandi-uji-1';
const MEDAN = { alamat: 'Jl. Dr. Mansyur, Medan', detail: 'Pagar hijau', lat: 3.5659, lng: 98.6559 };
const JPG = Buffer.concat([Buffer.from([0xff, 0xd8, 0xff, 0xe0]), Buffer.alloc(64)]);

let app: FastifyInstance;
let urutan = 0;
type Akun = { token: string; id: number; noHp: string };
type Metode = 'GET' | 'POST' | 'PUT' | 'PATCH';

async function minta(metode: Metode, url: string, akun?: Akun, isi?: object, ip = `10.0.${urutan >> 8}.${urutan++ & 255}`) {
  const r = await app.inject({ method: metode, url, payload: isi, remoteAddress: ip, headers: akun ? { authorization: `Bearer ${akun.token}` } : {} });
  return { status: r.statusCode, isi: r.body ? r.json() : undefined };
}
async function harus(status: number, ...arg: Parameters<typeof minta>) {
  const r = await minta(...arg);
  assert.equal(r.status, status, `${arg[0]} ${arg[1]}: ${JSON.stringify(r.isi)}`);
  return r.isi;
}
async function daftar(peran: 'penjual' | 'pembeli', nama = 'Uji', posisi = {}): Promise<Akun> {
  const noHp = `0812${String(1_000_000 + urutan++)}`;
  const r = await harus(201, 'POST', '/auth/daftar', undefined, {
    peran, nama, noHp, kataSandi: SANDI, alamat: { ...MEDAN, ...posisi },
    ...(peran === 'penjual' ? { namaUsaha: `Usaha ${nama}`, kategoriUsaha: 'UMKM Kuliner' } : {}),
  });
  return { token: r.token, id: r.pengguna.id, noHp };
}
async function unggah(akun: Akun, jenis: string, isi: Buffer = JPG) {
  const b = 'batas';
  const payload = Buffer.concat([
    Buffer.from(`--${b}\r\nContent-Disposition: form-data; name="foto"; filename="a.jpg"\r\nContent-Type: image/jpeg\r\n\r\n`), isi, Buffer.from(`\r\n--${b}--\r\n`)]);
  const r = await app.inject({ method: 'POST', url: `/unggahan/${jenis}`, payload, headers: { authorization: `Bearer ${akun.token}`, 'content-type': `multipart/form-data; boundary=${b}` } });
  return { status: r.statusCode, isi: r.json() };
}
async function buatPangan(akun: Akun, tujuan: 'jual' | 'donasi', ubah = {}) {
  const { isi } = await unggah(akun, 'pangan');
  return harus(201, 'POST', '/pangan', akun, { tujuan, nama: 'Roti Enak', kategori: 'roti_kue', beratGram: 250, foto: isi.foto, ...ubah });
}
async function terbit(akun: Akun, tujuan: 'jual' | 'donasi', ubah = {}) {
  const p = await buatPangan(akun, tujuan, ubah);
  return harus(200, 'POST', `/pangan/${p.id}/terbitkan`, akun, tujuan === 'jual' ? { harga: 15_000 } : {});
}
async function ajukan(akun: Akun, alasan = 'Butuh roti untuk anak panti') {
  const { isi } = await unggah(akun, 'bukti');
  return harus(201, 'POST', '/bantuan', akun, { nama: 'Panti Uji', mewakili: 'Yayasan', alasan, bukti: isi.foto });
}
const pesan = (panganId: number, ubah = {}) => ({ panganId, pengiriman: 'ambil', metodeBayar: 'tunai', total: 15_000, ...ubah });

before(async () => {
  const url = new URL(config.DATABASE_URL);
  const nama = url.pathname.slice(1);
  url.pathname = '/postgres';
  const admin = new pg.Client({ connectionString: url.toString() });
  await admin.connect();
  await admin.query(`DROP DATABASE IF EXISTS ${pg.escapeIdentifier(nama)}`);
  await admin.query(`CREATE DATABASE ${pg.escapeIdentifier(nama)}`);
  await admin.end();
  await (await import('../src/migrasi.js')).jalankanMigrasi();
  app = await (await import('../src/app.js')).buatApp();
});
after(async () => {
  await app.close();
  await kolam.end();
});

test('daftar, masuk dengan OTP, dan keluar', async () => {
  const a = await daftar('penjual', 'Zahran');
  const saya = await harus(200, 'GET', '/saya', a);
  assert.equal(saya.noHp, `62${a.noHp.slice(1)}`);
  assert.equal(saya.alamat.alamat, MEDAN.alamat);
  assert.ok(!('kata_sandi' in saya));

  const isi = { peran: 'pembeli', nama: 'X', noHp: `+62 ${a.noHp.slice(1)}`, kataSandi: SANDI, alamat: MEDAN };
  await harus(409, 'POST', '/auth/daftar', undefined, isi);
  await harus(422, 'POST', '/auth/daftar', undefined, { ...isi, noHp: '123' });
  await harus(422, 'POST', '/auth/daftar', undefined, { ...isi, noHp: '081299998888', kataSandi: 'pendek' });
  await harus(422, 'POST', '/auth/daftar', undefined, { ...isi, noHp: '081299998888', alamat: undefined });

  await harus(401, 'POST', '/auth/masuk', undefined, { noHp: a.noHp, kataSandi: 'salah-sekali' });
  const otp = await harus(200, 'POST', '/auth/masuk', undefined, { noHp: a.noHp, kataSandi: SANDI });
  const salah = otp.kodeUji === '00000' ? '11111' : '00000';
  await harus(422, 'POST', '/auth/otp/verifikasi', undefined, { otpId: otp.otpId, kode: salah });
  const masuk = await harus(200, 'POST', '/auth/otp/verifikasi', undefined, { otpId: otp.otpId, kode: otp.kodeUji });
  await harus(410, 'POST', '/auth/otp/verifikasi', undefined, { otpId: otp.otpId, kode: otp.kodeUji });

  const sesi = { ...a, token: masuk.token };
  await harus(204, 'POST', '/auth/keluar', sesi);
  await harus(401, 'GET', '/saya', sesi);
  await harus(200, 'GET', '/saya', a);
});

test('OTP hangus setelah 5 kali salah, dan kirim ulang dibatasi', async () => {
  const a = await daftar('pembeli');
  const otp = await harus(200, 'POST', '/auth/masuk', undefined, { noHp: a.noHp, kataSandi: SANDI });
  const salah = otp.kodeUji === '00000' ? '11111' : '00000';
  for (let i = 0; i < 5; i++) await harus(422, 'POST', '/auth/otp/verifikasi', undefined, { otpId: otp.otpId, kode: salah });
  await harus(410, 'POST', '/auth/otp/verifikasi', undefined, { otpId: otp.otpId, kode: otp.kodeUji });

  await harus(429, 'POST', '/auth/otp/kirim-ulang', undefined, { otpId: otp.otpId });
  await kolam.query(`UPDATE otp SET dikirim_pada = now() - interval '1 minute' WHERE id = $1`, [otp.otpId]);
  const baru = await harus(200, 'POST', '/auth/otp/kirim-ulang', undefined, { otpId: otp.otpId });
  await harus(200, 'POST', '/auth/otp/verifikasi', undefined, { otpId: baru.otpId, kode: baru.kodeUji });
});

test('lupa kata sandi mengganti sandi dan mengeluarkan semua perangkat', async () => {
  const a = await daftar('pembeli');
  const tidakTerdaftar = await harus(200, 'POST', '/auth/lupa-sandi', undefined, { noHp: '081311112222' });
  assert.ok(tidakTerdaftar.otpId);
  const otp = await harus(200, 'POST', '/auth/lupa-sandi', undefined, { noHp: a.noHp });
  const { izin, token } = await harus(200, 'POST', '/auth/otp/verifikasi', undefined, { otpId: otp.otpId, kode: otp.kodeUji });
  assert.equal(token, undefined);
  await harus(204, 'POST', '/auth/sandi-baru', undefined, { izin, kataSandi: 'sandi-uji-2' });
  await harus(410, 'POST', '/auth/sandi-baru', undefined, { izin, kataSandi: 'sandi-uji-3' });
  await harus(401, 'GET', '/saya', a);
  await harus(401, 'POST', '/auth/masuk', undefined, { noHp: a.noHp, kataSandi: SANDI });
  await harus(200, 'POST', '/auth/masuk', undefined, { noHp: a.noHp, kataSandi: 'sandi-uji-2' });
});

test('ubah nama, kata sandi, dan alamat', async () => {
  const a = await daftar('pembeli');
  assert.equal((await harus(200, 'PATCH', '/saya', a, { nama: ' Dewi ' })).nama, 'Dewi');
  await harus(422, 'PUT', '/saya/kata-sandi', a, { lama: 'bukan-ini', baru: 'sandi-uji-9' });
  await harus(204, 'PUT', '/saya/kata-sandi', a, { lama: SANDI, baru: 'sandi-uji-9' });
  await harus(200, 'GET', '/saya', a);

  const kedua = await harus(201, 'POST', '/alamat', a, { ...MEDAN, alamat: 'Jl. Kedua' });
  const daftarAlamat = await harus(200, 'GET', '/alamat', a);
  assert.deepEqual(daftarAlamat.map((x: { utama: boolean }) => x.utama), [true, false]);
  assert.equal(daftarAlamat[0].id, kedua.id);
  await harus(200, 'PUT', `/alamat/${daftarAlamat[1].id}/utama`, a);
  const lain = await daftar('pembeli');
  await harus(404, 'PUT', `/alamat/${kedua.id}/utama`, lain);
  assert.equal((await harus(200, 'GET', '/saya', lain)).alamat.alamat, MEDAN.alamat);
});

test('batas percobaan masuk', async () => {
  const isi = { noHp: '081300000000', kataSandi: 'x' };
  for (let i = 0; i < 10; i++) await minta('POST', '/auth/masuk', undefined, isi, '10.9.9.9');
  await harus(429, 'POST', '/auth/masuk', undefined, isi, '10.9.9.9');
});

test('foto: isi diperiksa, ukuran dibatasi, bukti tidak bisa dibuka lewat web', async () => {
  const a = await daftar('pembeli');
  assert.equal((await unggah(a, 'pangan', Buffer.from('<script>'))).status, 422);
  assert.equal((await unggah(a, 'pangan', Buffer.concat([JPG, Buffer.alloc(5 * 1024 * 1024)]))).status, 413);
  const pangan = (await unggah(a, 'pangan')).isi.foto;
  const bukti = (await unggah(a, 'bukti')).isi.foto;
  assert.equal((await app.inject(`/foto/${pangan}`)).statusCode, 200);
  assert.equal((await app.inject(`/foto/${bukti}`)).statusCode, 404);
  assert.equal((await app.inject(`/foto/..%2fbukti%2f${bukti}`)).statusCode >= 400, true);
});

test('jual: ambil sendiri sampai selesai', async () => {
  const j = await daftar('penjual', 'Toko');
  const b = await daftar('pembeli', 'Arief');
  const draf = await buatPangan(j, 'jual');
  assert.deepEqual([draf.status, draf.layak, draf.masaTahanHari, draf.rekomendasiHarga, draf.sumberVerifikasi], ['draf', true, 2, 15_000, 'aturan']);
  await harus(409, 'POST', '/pesanan', b, pesan(draf.id));
  await harus(200, 'POST', `/pangan/${draf.id}/terbitkan`, j, { harga: 15_000 });
  await harus(409, 'POST', `/pangan/${draf.id}/terbitkan`, j, {});

  const toko = await harus(200, 'GET', '/pangan?cari=usaha%20toko', b);
  assert.deepEqual(toko.map((p: { id: number }) => p.id), [draf.id]);
  assert.equal(toko[0].jarakKm, 0);
  assert.equal((await harus(200, 'GET', '/pangan?kategori=pokok&cari=toko', b)).length, 0);
  await harus(403, 'GET', '/pangan', j);

  await harus(422, 'POST', '/pesanan', b, pesan(draf.id, { metodeBayar: undefined }));
  await harus(409, 'POST', '/pesanan', b, pesan(draf.id, { total: 1000 }));
  const o = await harus(201, 'POST', '/pesanan', b, pesan(draf.id));
  assert.equal(o.total, 15_000);
  await harus(409, 'POST', `/pangan/${draf.id}/batalkan`, j);

  const dariPenjual = await harus(200, 'GET', `/pesanan/${o.id}`, j);
  assert.equal(dariPenjual.pembeli.nama, 'Arief');
  assert.equal(dariPenjual.pembeli.alamat, null, 'alamat tidak perlu bila diambil sendiri');
  const orangLain = await daftar('pembeli');
  await harus(404, 'GET', `/pesanan/${o.id}`, orangLain);
  await harus(404, 'GET', `/pesanan/${o.id}/pesan`, orangLain);

  await harus(409, 'POST', `/pesanan/${o.id}/selesai`, b);
  await harus(403, 'POST', `/pesanan/${o.id}/kirim`, b);
  await harus(200, 'POST', `/pesanan/${o.id}/kirim`, j);
  await harus(409, 'POST', `/pesanan/${o.id}/batalkan`, j);

  const p1 = await harus(201, 'POST', `/pesanan/${o.id}/pesan`, b, { isi: 'Halo' });
  await harus(201, 'POST', `/pesanan/${o.id}/pesan`, j, { isi: 'Sudah siap' });
  const obrolan = await harus(200, 'GET', `/pesanan/${o.id}/pesan?setelah=${p1.id}`, b);
  assert.deepEqual(obrolan.pesan.map((p: { isi: string; dariSaya: boolean }) => [p.isi, p.dariSaya]), [['Sudah siap', false]]);

  await harus(200, 'POST', `/pesanan/${o.id}/selesai`, j);
  await harus(409, 'POST', `/pesanan/${o.id}/pesan`, b, { isi: 'Halo lagi' });
  const akhir = await harus(200, 'GET', `/pesanan/${o.id}`, j);
  assert.deepEqual([akhir.status, akhir.pembeli.nama, akhir.pembeli.noHp], ['selesai', null, null]);
  assert.deepEqual(await harus(200, 'GET', '/penjual/dampak', j), { terjualGram: 250, didonasikanGram: 0 });
  assert.deepEqual((await harus(200, 'GET', '/notifikasi', b)).map((n: { judul: string }) => n.judul), ['Pesanan Selesai', 'Pangan Siap Diambil']);
});

test('jual: diantar, hanya pembeli yang bisa menyelesaikan', async () => {
  const j = await daftar('penjual');
  const b = await daftar('pembeli', 'Arief', { lat: 3.6, lng: 98.7 });
  const p = await terbit(j, 'jual');
  await harus(422, 'POST', '/pesanan', b, pesan(p.id, { pengiriman: 'antar', total: 24_000 }));
  const o = await harus(201, 'POST', '/pesanan', b, pesan(p.id, { pengiriman: 'antar', kurir: 'Gosend', total: 24_000, metodeBayar: 'qris' }));
  assert.deepEqual([o.ongkir, o.total, o.kurir], [9000, 24_000, 'Gosend']);
  assert.ok(o.jarakKm > 5 && o.jarakKm < 8);
  const kirim = await harus(200, 'POST', `/pesanan/${o.id}/kirim`, j);
  assert.equal(kirim.pembeli.alamat, `${MEDAN.alamat} - ${MEDAN.detail}`);
  assert.ok(new Date(kirim.estimasiTiba) > new Date());
  await harus(403, 'POST', `/pesanan/${o.id}/selesai`, j);
  await harus(200, 'POST', `/pesanan/${o.id}/selesai`, b);
});

test('rute jalan: arah sesuai pengiriman, diingat, dan tertutup setelah selesai', async () => {
  const diminta: string[] = [];
  const osrm = createServer((req, res) => {
    diminta.push(req.url!);
    res.setHeader('content-type', 'application/json');
    res.end(JSON.stringify({ code: 'Ok', routes: [{ geometry: { coordinates: [[98.64, 3.57], [98.65, 3.571]] } }] }));
  });
  await new Promise<void>((r) => osrm.listen(0, 'localhost', r));
  const asli = config.OSRM_URL;
  config.OSRM_URL = `http://localhost:${(osrm.address() as { port: number }).port}`;
  try {
    const j = await daftar('penjual', 'Rute', { lat: 3.57, lng: 98.63 }), b = await daftar('pembeli'), lain = await daftar('pembeli');
    const antar = await harus(201, 'POST', '/pesanan', b, pesan((await terbit(j, 'jual')).id, { pengiriman: 'antar', kurir: 'Gosend', total: 24_000 }));
    const { titik } = await harus(200, 'GET', `/pesanan/${antar.id}/rute`, b);
    assert.deepEqual(titik, [[3.57, 98.63], [3.57, 98.64], [3.571, 98.65], [MEDAN.lat, MEDAN.lng]]);
    assert.match(diminta[0]!, /driving\/98\.63000,3\.57000;98\.65590,3\.56590\?/);
    await harus(200, 'GET', `/pesanan/${antar.id}/rute`, j);
    assert.equal(diminta.length, 1);
    await harus(404, 'GET', `/pesanan/${antar.id}/rute`, lain);

    // Penjual tidak melihat alamat pembeli yang mengambil sendiri; pembeli melihat rute menuju toko.
    const ambil = await harus(201, 'POST', '/pesanan', b, pesan((await terbit(j, 'jual')).id));
    await harus(404, 'GET', `/pesanan/${ambil.id}/rute`, j);
    await harus(200, 'GET', `/pesanan/${ambil.id}/rute`, b);
    assert.match(diminta[1]!, /driving\/98\.65590,3\.56590;98\.63000,3\.57000\?/);

    await harus(200, 'POST', `/pesanan/${antar.id}/kirim`, j);
    await harus(200, 'POST', `/pesanan/${antar.id}/selesai`, b);
    await harus(404, 'GET', `/pesanan/${antar.id}/rute`, j);
  } finally {
    config.OSRM_URL = asli;
    osrm.close();
  }
});

test('cek pangan dengan Gemini', async () => {
  const fetchAsli = globalThis.fetch, { VERIFIKASI, GEMINI_API_KEY } = config;
  let kiriman: any, balasan: () => Response;
  Object.assign(config, { VERIFIKASI: 'gemini', GEMINI_API_KEY: 'kunci-uji' });
  globalThis.fetch = async (_, init) => {
    kiriman = { kunci: new Headers(init!.headers).get('x-goog-api-key'), ...JSON.parse(init!.body as string) };
    return balasan();
  };
  const jawab = (nilai: object, status = 'completed') => () =>
    Response.json({ status, steps: [{ type: 'thought' }, { type: 'model_output', content: [{ type: 'text', text: JSON.stringify(nilai) }] }] });
  const jamuran = { layak: false, masa_tahan_hari: 0, rekomendasi_harga: 0, catatan: 'Ada jamur.' };
  const isi = async (akun: Akun) => ({ tujuan: 'jual', nama: 'Roti', kategori: 'roti_kue', beratGram: 250, foto: (await unggah(akun, 'pangan')).isi.foto });
  try {
    const j = await daftar('penjual', 'Gemini');
    balasan = jawab({ layak: true, masa_tahan_hari: 0, rekomendasi_harga: 12_000, catatan: 'Tampak segar.' });
    const segar = await buatPangan(j, 'jual');
    assert.deepEqual([segar.layak, segar.masaTahanHari, segar.rekomendasiHarga, segar.catatan, segar.sumberVerifikasi], [true, 1, 12_000, 'Tampak segar.', 'ai']);
    assert.deepEqual([kiriman.kunci, kiriman.store, kiriman.input[0]], ['kunci-uji', false, { type: 'image', data: JPG.toString('base64'), mime_type: 'image/jpeg' }]);
    assert.deepEqual(Object.keys(kiriman.response_format.schema).sort(), ['additionalProperties', 'properties', 'required', 'type']);

    balasan = jawab(jamuran);
    const jelek = await buatPangan(j, 'jual');
    assert.equal(jelek.layak, false);
    await harus(422, 'POST', `/pangan/${jelek.id}/terbitkan`, j, { harga: 10_000 });

    // Jawaban yang gagal atau tidak lengkap tidak boleh dianggap layak.
    for (const b of [() => new Response('kuota habis', { status: 429 }), jawab(jamuran, 'incomplete'), jawab({ layak: true })]) {
      balasan = b;
      await harus(503, 'POST', '/pangan', j, await isi(j));
    }
  } finally {
    globalThis.fetch = fetchAsli;
    Object.assign(config, { VERIFIKASI, GEMINI_API_KEY });
  }
});

test('rute jalan gangguan memberi 503', async () => {
  const asli = config.OSRM_URL;
  config.OSRM_URL = 'http://localhost:1';
  try {
    const j = await daftar('penjual', 'Gangguan', { lat: 3.6 }), b = await daftar('pembeli');
    const o = await harus(201, 'POST', '/pesanan', b, pesan((await terbit(j, 'jual')).id));
    await harus(503, 'GET', `/pesanan/${o.id}/rute`, b);
  } finally {
    config.OSRM_URL = asli;
  }
});

test('dua pembeli bersamaan: hanya satu yang dapat', async () => {
  const j = await daftar('penjual');
  const calon = await Promise.all(Array.from({ length: 6 }, () => daftar('pembeli')));
  const p = await terbit(j, 'jual');
  const hasil = await Promise.all(calon.map((b) => minta('POST', '/pesanan', b, pesan(p.id))));
  assert.deepEqual(hasil.map((h) => h.status).sort(), [201, 409, 409, 409, 409, 409]);
});

test('pangan kedaluwarsa hilang dari daftar dan ditarik', async () => {
  const j = await daftar('penjual', 'Basi');
  const b = await daftar('pembeli');
  const p = await terbit(j, 'jual');
  await kolam.query(`UPDATE pangan SET kedaluwarsa_pada = now() - interval '1 minute' WHERE id = $1`, [p.id]);
  assert.equal((await harus(200, 'GET', '/pangan?cari=basi', b)).length, 0);
  await harus(409, 'POST', '/pesanan', b, pesan(p.id));
  assert.equal((await harus(200, 'GET', '/penjual/pangan', j)).length, 0);
  assert.equal((await harus(200, 'GET', '/notifikasi', j))[0].jenis, 'batal');
});

test('pangan tidak layak tidak bisa disalurkan, dan milik orang lain tidak bisa disentuh', async () => {
  const j = await daftar('penjual');
  const lain = await daftar('penjual');
  const p = await buatPangan(j, 'jual');
  await harus(404, 'POST', `/pangan/${p.id}/terbitkan`, lain, {});
  await harus(404, 'POST', `/pangan/${p.id}/batalkan`, lain);
  await kolam.query('UPDATE pangan SET layak = false WHERE id = $1', [p.id]);
  await harus(422, 'POST', `/pangan/${p.id}/terbitkan`, j, {});
});

test('donasi: pengajuan, pilih penerima, batal kembali ke antrean, lalu selesai', async () => {
  const j = await daftar('penjual', 'Dermawan');
  const dekat = await daftar('pembeli', 'Dekat');
  const jauh = await daftar('pembeli', 'Jauh', { lat: 3.7 });
  assert.equal((await harus(200, 'GET', '/bantuan', dekat)).status, 'belum_ada');
  await ajukan(jauh, 'Butuh beras');
  await ajukan(dekat);
  assert.equal((await harus(200, 'GET', '/bantuan', dekat)).status, 'disetujui');
  const { isi } = await unggah(dekat, 'bukti');
  await harus(409, 'POST', '/bantuan', dekat, { nama: 'X', mewakili: 'Individu', alasan: 'Lagi', bukti: isi.foto });

  const p = await terbit(j, 'donasi');
  assert.equal(p.harga, null);
  const calon = await harus(200, 'GET', `/pangan/${p.id}/penerima`, j);
  assert.deepEqual(calon.map((c: { cocok: number }) => c.cocok), [80, 18]);
  assert.deepEqual(Object.keys(calon[0]).sort(), ['cocok', 'id', 'jarakKm', 'jenis', 'kebutuhan', 'nama']);
  assert.equal((await harus(200, 'GET', `/pangan/${p.id}/penerima?urut=membutuhkan`, j))[0].id, calon[1].id);

  const batal = await harus(201, 'POST', `/pangan/${p.id}/salurkan`, j, { pengajuanId: calon[0].id });
  await harus(409, 'POST', `/pangan/${p.id}/salurkan`, j, { pengajuanId: calon[1].id });
  await harus(204, 'POST', `/pesanan/${batal.pesananId}/batalkan`, j);
  assert.equal((await harus(200, 'GET', '/bantuan', dekat)).status, 'disetujui');
  assert.equal((await harus(200, 'GET', '/pesanan?jenis=bantuan', dekat)).length, 0);

  const p2 = await terbit(j, 'donasi');
  const { pesananId } = await harus(201, 'POST', `/pangan/${p2.id}/salurkan`, j, { pengajuanId: calon[0].id });
  const saya = await harus(200, 'GET', '/penjual/pangan', j);
  assert.deepEqual([saya[0].penerima, saya[0].pesananId], ['Panti Uji', pesananId]);
  await harus(200, 'POST', `/pesanan/${pesananId}/kirim`, j);
  await harus(200, 'POST', `/pesanan/${pesananId}/selesai`, dekat);
  assert.equal((await harus(200, 'GET', '/bantuan', dekat)).status, 'selesai');
  assert.ok((await harus(200, 'GET', '/bantuan', dekat)).bolehLagiPada);
  await harus(409, 'POST', '/bantuan', dekat, { nama: 'X', mewakili: 'Individu', alasan: 'Lagi', bukti: isi.foto });
  assert.equal((await harus(200, 'GET', '/penjual/pangan', j))[0].penerima, 'Nama Disembunyikan');
});
