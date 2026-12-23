import '../utils/app_assets.dart';
import 'bantuan.dart';
import 'notifikasi.dart';
import 'pangan.dart';

/// Data contoh sesuai desain Figma, dipakai saat aplikasi berjalan tanpa server.
abstract final class DummyData {
  static const alamatPembeli = 'Jalan Setia Budi , Medan Sumatera Utara..........';
  static const alamatKedua =
      ' Jalan Dr. T. Mansur Nomor 9, Padang Bulan, Kecamatan Medan Baru, Kota Medan.';
  static const alamatUsaha = 'Jalan Jamin Ginting Medan, Sumatera Utara';

  static const rotiEnak = Pangan(
    nama: 'Roti Enak',
    kategori: 'Roti & Kue',
    berat: '250g',
    harga: 'Rp 15.000',
    penyalur: 'Zahran Backery',
    jarak: '1.5',
  );

  // Beranda penjual
  static const aktivitasTerakhir = [
    Pangan(nama: 'Roti Enak', kategori: 'Roti & Kue', berat: '250g', status: StatusPangan.dijual),
    Pangan(nama: 'Sayur Bu Fitri', kategori: 'Sayur & Buah', berat: '5kg', foto: 'sayur', status: StatusPangan.terjual),
    Pangan(nama: 'Roti Reagan', kategori: 'Roti & Kue', berat: '250g', foto: 'roti_reagan', status: StatusPangan.didonasikan),
  ];

  // Pangan saya (penjual)
  static const _sayurBuFitri =
      Pangan(nama: 'Sayur Bu Fitri', kategori: 'Sayuran & Buah', berat: '5kg', harga: 'Rp 75.000', foto: 'sayur');
  static const penjualanAktif = [rotiEnak, rotiEnak];
  static const penjualanProses = [rotiEnak, _sayurBuFitri];
  static const penjualanSelesai = [rotiEnak];

  static const donasiAktif = [Pangan(nama: 'Roti Enak', kategori: 'Roti & Kue', berat: '250g')];
  static const donasiPenerima = [
    Pangan(nama: 'Roti Enak', kategori: 'Roti & Kue', berat: '250g', penerima: 'Panti Asuhan Fasilkom'),
  ];

  // Beranda pembeli
  static const panganTerdekat = [
    rotiEnak,
    Pangan(
      nama: 'Reagan Roti',
      kategori: 'Roti & Kue',
      berat: '250g',
      harga: 'Rp 15.000',
      foto: 'roti_reagan',
      penyalur: 'Zahran Backery',
      jarak: '1.2',
    ),
    Pangan(
      nama: 'Reagan Roti',
      kategori: 'Sayuran & Buah',
      berat: '1kg',
      harga: 'Rp 12.000',
      foto: 'sayur',
      penyalur: 'Fitri Sayur',
      jarak: '1.2',
    ),
  ];

  static const rekomendasi = [
    rotiEnak,
    Pangan(nama: 'Ayam Penyet', kategori: 'Makanan Siap Saji', berat: '200g', harga: 'Rp 7.000', foto: 'ayam_penyet'),
    Pangan(nama: 'Ikan Nila', kategori: 'Bahan Pokok', berat: '2kg', harga: 'Rp 70.000', foto: 'ikan_nila'),
  ];

  static const daftarPangan = [
    rotiEnak,
    Pangan(
      nama: 'Roti Enak',
      kategori: 'Makanan Siap Sajii',
      berat: '300g',
      harga: 'Rp 7.000',
      foto: 'ayam_penyet',
      penyalur: 'Raja Ayam',
      jarak: '1.5',
    ),
    Pangan(
      nama: 'Roti Majapahit',
      kategori: 'Roti & Kue',
      berat: '250g',
      harga: 'Rp 25.000',
      foto: 'sourdough',
      penyalur: 'Zahran Backery',
      jarak: '1.5',
    ),
    Pangan(
      nama: 'Sayur Segar',
      kategori: 'Sayuran & buah',
      berat: '2Kg',
      harga: 'Rp 75.000',
      foto: 'sayur',
      penyalur: 'Fitri Sayur',
      jarak: '1.5',
    ),
  ];

  // Pesanan pembeli
  static const _pesananRoti = Pangan(
    nama: 'Roti Enak',
    kategori: 'Roti & Kue',
    berat: '250g',
    harga: 'Rp 24.000',
    penyalur: 'Zahran Backery',
    status: StatusPangan.proses,
  );
  static const _pesananReagan = Pangan(
    nama: 'Reagan Roti',
    kategori: 'Roti & Kue',
    berat: '250g',
    harga: 'Rp 15.000',
    foto: 'roti_reagan',
    penyalur: 'Zahran Backery',
    status: StatusPangan.pengantaran,
  );
  static const pembelianProses = [_pesananRoti, _pesananReagan];

  // Notifikasi
  static const notifikasiPenjual = [
    Notifikasi(
      image: AppAssets.notifTerjual,
      judul: 'Panganmu Berhasil Terjual',
      sorotan: 'Tomat Segar 2 kg',
      isi: ' telah dibeli oleh pelanggan',
      kelompok: 'Hari ini',
    ),
    Notifikasi(
      image: AppAssets.notifDonasi,
      judul: 'Pangan Berhasil Didonasikan',
      sorotan: 'Roti Reagan 5 kg',
      isi: ' telah dibeli berhasil didonasikan ke penerima',
      kelompok: 'Hari ini',
    ),
    Notifikasi(
      image: AppAssets.notifDiterima,
      judul: 'Pangan Sudah Diterima',
      sorotan: 'Ayam Segar 5 kg',
      isi: ' telah dibeli berhasil diterima',
      kelompok: 'Kemarin',
    ),
    Notifikasi(
      image: AppAssets.notifTerjual,
      judul: 'Panganmu Berhasil Terjual',
      sorotan: 'Ayam Segar 5 kg',
      isi: ' telah dibeli oleh pelanggan',
      kelompok: 'Kemarin',
    ),
  ];
  static const notifikasiPembeli = [
    Notifikasi(
      image: AppAssets.notifSiap,
      judul: 'Pangan Siap diambil',
      isi: 'Pesanan Roti Enak sudah siap diambil di Zahran Bakery',
      kelompok: 'Hari ini',
    ),
    Notifikasi(
      image: AppAssets.notifBantuan,
      judul: 'Bantuan Pangan Diterima',
      isi: 'Permintaan bantuanmu telah\ndisetujui. Pangan siap diambil',
      kelompok: 'Hari ini',
    ),
    Notifikasi(
      image: AppAssets.notifDiantar,
      judul: 'Pesanan Sedang Diantar',
      sorotan: 'Pesanan Ayam Penyet',
      isi: ' sedang dalam perjalanan menuju lokasimu',
      kelompok: 'Kemarin',
    ),
  ];

  // Donasi
  static const calonPenerima = [
    Penerima(jenis: 'Yayasan', nama: 'Panti Asuhan Fasilkom', kebutuhan: 'Roti & Kue', jarak: '1.5', cocok: 94),
    Penerima(jenis: 'Yayasan', nama: 'Panti Jompo Drian', kebutuhan: 'Roti & Kue', jarak: '2.5', cocok: 87),
    Penerima(jenis: 'Individu', nama: 'Pak Zahran', kebutuhan: 'Makanan Siap Saji', jarak: '1.9', cocok: 83),
  ];
}
