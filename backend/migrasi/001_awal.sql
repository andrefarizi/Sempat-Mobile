CREATE TABLE pengguna (
  id            bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  peran         text NOT NULL CHECK (peran IN ('penjual', 'pembeli')),
  nama          text NOT NULL,
  no_hp         text NOT NULL UNIQUE,
  kata_sandi    text NOT NULL,
  nama_usaha    text,
  kategori_usaha text,
  dibuat_pada   timestamptz NOT NULL DEFAULT now(),
  CHECK (peran <> 'penjual' OR (nama_usaha IS NOT NULL AND kategori_usaha IS NOT NULL))
);

-- Token hanya disimpan dalam bentuk hash.
CREATE TABLE sesi (
  token_hash    text PRIMARY KEY,
  pengguna_id   bigint NOT NULL REFERENCES pengguna ON DELETE CASCADE,
  berlaku_sampai timestamptz NOT NULL,
  dibuat_pada   timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX ON sesi (pengguna_id);

CREATE TABLE otp (
  id            uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tujuan        text NOT NULL CHECK (tujuan IN ('masuk', 'sandi')),
  no_hp         text NOT NULL,
  -- null bila nomor tidak terdaftar; permintaan tetap dijawab sama agar nomor tidak bisa ditebak.
  pengguna_id   bigint REFERENCES pengguna ON DELETE CASCADE,
  kode_hash     text NOT NULL,
  percobaan     int NOT NULL DEFAULT 0,
  berlaku_sampai timestamptz NOT NULL,
  dikirim_pada  timestamptz NOT NULL DEFAULT now(),
  dipakai_pada  timestamptz,
  -- Terisi setelah OTP "sandi" benar; dipakai sekali untuk mengganti kata sandi.
  izin_hash     text
);

CREATE TABLE alamat (
  id            bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  pengguna_id   bigint NOT NULL REFERENCES pengguna ON DELETE CASCADE,
  alamat        text NOT NULL,
  detail        text NOT NULL DEFAULT '',
  lat           double precision NOT NULL CHECK (lat BETWEEN -90 AND 90),
  lng           double precision NOT NULL CHECK (lng BETWEEN -180 AND 180),
  utama         boolean NOT NULL DEFAULT false,
  dibuat_pada   timestamptz NOT NULL DEFAULT now()
);
CREATE UNIQUE INDEX satu_alamat_utama ON alamat (pengguna_id) WHERE utama;
CREATE INDEX ON alamat (pengguna_id);

CREATE TABLE pangan (
  id            bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  penjual_id    bigint NOT NULL REFERENCES pengguna ON DELETE CASCADE,
  tujuan        text NOT NULL CHECK (tujuan IN ('jual', 'donasi')),
  nama          text NOT NULL,
  kategori      text NOT NULL CHECK (kategori IN ('pokok', 'sayur_buah', 'siap_saji', 'roti_kue', 'lainnya')),
  berat_gram    int NOT NULL CHECK (berat_gram > 0),
  harga         int CHECK (harga >= 0),
  foto          text NOT NULL,
  status        text NOT NULL DEFAULT 'draf' CHECK (status IN ('draf', 'aktif', 'dipesan', 'selesai', 'dibatalkan')),
  -- Hasil verifikasi
  layak         boolean NOT NULL,
  masa_tahan_hari int NOT NULL CHECK (masa_tahan_hari >= 0),
  rekomendasi_harga int NOT NULL CHECK (rekomendasi_harga >= 0),
  catatan       text NOT NULL,
  sumber_verifikasi text NOT NULL CHECK (sumber_verifikasi IN ('aturan', 'claude')),
  diverifikasi_pada timestamptz NOT NULL DEFAULT now(),
  terbit_pada   timestamptz,
  kedaluwarsa_pada timestamptz NOT NULL,
  CHECK (status IN ('draf', 'dibatalkan') OR tujuan = 'donasi' OR harga IS NOT NULL),
  CHECK (status IN ('draf', 'dibatalkan') OR layak)
);
CREATE INDEX ON pangan (penjual_id, status);
CREATE INDEX pangan_dijual ON pangan (terbit_pada DESC) WHERE tujuan = 'jual' AND status = 'aktif';

CREATE TABLE pengajuan_bantuan (
  id            bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  pembeli_id    bigint NOT NULL REFERENCES pengguna ON DELETE CASCADE,
  nama          text NOT NULL,
  mewakili      text NOT NULL CHECK (mewakili IN ('Individu', 'Yayasan', 'Kelompok')),
  alasan        text NOT NULL,
  -- Kategori yang disebut di alasan; kosong berarti semua pangan.
  kebutuhan     text[] NOT NULL DEFAULT '{}',
  bukti         text NOT NULL,
  status        text NOT NULL DEFAULT 'ditinjau' CHECK (status IN ('ditinjau', 'disetujui', 'disalurkan', 'selesai', 'ditolak')),
  dibuat_pada   timestamptz NOT NULL DEFAULT now(),
  selesai_pada  timestamptz
);
CREATE UNIQUE INDEX satu_pengajuan_berjalan ON pengajuan_bantuan (pembeli_id)
  WHERE status IN ('ditinjau', 'disetujui', 'disalurkan');

CREATE TABLE pesanan (
  id            bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  jenis         text NOT NULL CHECK (jenis IN ('pembelian', 'bantuan')),
  pangan_id     bigint NOT NULL REFERENCES pangan,
  penjual_id    bigint NOT NULL REFERENCES pengguna,
  pembeli_id    bigint NOT NULL REFERENCES pengguna,
  pengajuan_id  bigint REFERENCES pengajuan_bantuan,
  pengiriman    text NOT NULL CHECK (pengiriman IN ('ambil', 'antar')),
  kurir         text,
  harga         int NOT NULL CHECK (harga >= 0),
  ongkir        int NOT NULL CHECK (ongkir >= 0),
  metode_bayar  text CHECK (metode_bayar IN ('tunai', 'qris', 'transfer')),
  -- Alamat disalin supaya pesanan tidak berubah saat pembeli mengganti alamat.
  alamat_tujuan text NOT NULL,
  lat           double precision NOT NULL,
  lng           double precision NOT NULL,
  jarak_km      double precision NOT NULL,
  -- "dikirim" berarti siap diambil bila pengiriman = ambil.
  status        text NOT NULL DEFAULT 'disiapkan' CHECK (status IN ('disiapkan', 'dikirim', 'selesai', 'dibatalkan')),
  dibuat_pada   timestamptz NOT NULL DEFAULT now(),
  dikirim_pada  timestamptz,
  estimasi_tiba timestamptz,
  selesai_pada  timestamptz,
  CHECK ((jenis = 'bantuan') = (pengajuan_id IS NOT NULL)),
  CHECK (jenis = 'bantuan' OR metode_bayar IS NOT NULL)
);
-- Satu pangan hanya bisa punya satu pesanan yang tidak dibatalkan.
CREATE UNIQUE INDEX satu_pesanan_per_pangan ON pesanan (pangan_id) WHERE status <> 'dibatalkan';
CREATE INDEX ON pesanan (pembeli_id, dibuat_pada DESC);
CREATE INDEX ON pesanan (penjual_id, dibuat_pada DESC);

CREATE TABLE pesan (
  id            bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  pesanan_id    bigint NOT NULL REFERENCES pesanan ON DELETE CASCADE,
  pengirim_id   bigint NOT NULL REFERENCES pengguna,
  isi           text NOT NULL,
  dibuat_pada   timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX ON pesan (pesanan_id, id);

CREATE TABLE notifikasi (
  id            bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  pengguna_id   bigint NOT NULL REFERENCES pengguna ON DELETE CASCADE,
  -- Menentukan gambar di aplikasi.
  jenis         text NOT NULL CHECK (jenis IN ('terjual', 'donasi', 'diterima', 'siap', 'bantuan', 'diantar', 'batal')),
  judul         text NOT NULL,
  sorotan       text NOT NULL DEFAULT '',
  isi           text NOT NULL,
  dibuat_pada   timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX ON notifikasi (pengguna_id, id DESC);

-- Jarak garis lurus (haversine) dalam km.
CREATE FUNCTION jarak_km(lat1 double precision, lng1 double precision, lat2 double precision, lng2 double precision)
RETURNS double precision LANGUAGE sql IMMUTABLE AS $$
  SELECT 6371 * 2 * asin(least(1, sqrt(
    power(sin(radians(lat2 - lat1) / 2), 2)
    + cos(radians(lat1)) * cos(radians(lat2)) * power(sin(radians(lng2 - lng1) / 2), 2))))
$$;
