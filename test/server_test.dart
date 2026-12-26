// Menjalankan alur penjual dan pembeli lewat layar aplikasi terhadap backend sungguhan.
//
// Tidak ikut `flutter test` biasa. Nyalakan backend dengan database tes, lalu:
//   flutter test test/server_test.dart --dart-define=API_UJI=http://localhost:3100
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sempat/main.dart';
import 'package:sempat/routes/app_routes.dart';
import 'package:sempat/screens/pembeli/minta_bantuan/minta_bantuan_screen.dart';
import 'package:sempat/screens/penjual/form_pangan_screen.dart';
import 'package:sempat/services/api_client.dart';
import 'package:sempat/services/sempat_api.dart';
import 'package:sempat/services/session_service.dart';

import 'test_fonts.dart';

const _url = String.fromEnvironment('API_UJI');

/// Folder untuk menyimpan tangkapan layar, kosong bila tidak perlu.
const _folderFoto = String.fromEnvironment('FOTO');
const _sandi = 'sandi-uji-1';
const _fotoRoti = 'assets/images/foods/roti_enak.jpg';

/// Hanya localhost yang boleh dihubungi, jadi server peta tidak ikut terbebani.
class _HanyaLokal extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) => super.createHttpClient(context)
    ..connectionFactory = (uri, _, _) => uri.host == 'localhost'
        ? Socket.startConnect(uri.host, uri.port)
        : throw const SocketException('Diblokir saat tes');
}

late WidgetTester _t;

/// Memberi waktu jaringan sungguhan dan animasi untuk selesai.
Future<void> _tunggu([int kali = 6]) async {
  for (var i = 0; i < kali; i++) {
    await _t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
    await _t.pump(const Duration(milliseconds: 150));
  }
  expect(_t.takeException(), isNull);
}

Future<void> _sampai(Finder f, {String? alasan}) async {
  for (var i = 0; i < 40 && f.evaluate().isEmpty; i++) {
    await _tunggu(1);
  }
  final teks = [for (final w in _t.widgetList<Text>(find.byType(Text))) w.data ?? w.textSpan?.toPlainText()];
  expect(f, findsWidgets, reason: '${alasan ?? ''} Yang tampil: $teks');
}

Future<void> _tekan(String label) async {
  await _sampai(find.text(label));
  final target = find.text(label).last;
  // Ke tengah layar supaya tidak tertutup header atau tombol bawah.
  await Scrollable.ensureVisible(_t.element(target), alignment: .5);
  await _t.pump();
  await _t.tap(target);
  await _tunggu();
}

Future<void> _isi(int i, String nilai) async {
  final kotak = find.byType(TextField).at(i);
  await _t.ensureVisible(kotak);
  await _t.enterText(kotak, nilai);
  await _tunggu(1);
}

Future<void> _foto(String nama) async {
  if (_folderFoto.isEmpty) return;
  await _tunggu(3);
  final batas = _t.renderObject<RenderRepaintBoundary>(find.byKey(const ValueKey('foto')));
  await _t.runAsync(() async {
    final gambar = await batas.toImage();
    final png = await gambar.toByteData(format: ui.ImageByteFormat.png);
    await File('$_folderFoto/$nama.png').writeAsBytes(png!.buffer.asUint8List());
  });
}

/// Membuka aplikasi dari awal sebagai [sesi].
Future<void> _sebagai(Sesi sesi) async {
  await _t.pumpWidget(const SizedBox());
  await _t.runAsync(() => SessionService.simpan(sesi));
  await _t.pumpWidget(const RepaintBoundary(key: ValueKey('foto'), child: SempatApp()));
  await _tunggu(3);
  SempatApp.navigator.currentState!.pushNamedAndRemoveUntil(AppRoutes.homeOf(sesi.pengguna.role), (_) => false);
  await _tunggu();
}

Future<void> _buka(Widget layar) async {
  SempatApp.navigator.currentState!.push(MaterialPageRoute<void>(builder: (_) => layar));
  await _tunggu();
}

void main() {
  setUpAll(loadAppFonts);
  final awalan = '${DateTime.now().millisecondsSinceEpoch % 10000000}'.padLeft(7, '0');

  for (final (n, ukuran) in const [Size(411, 914), Size(360, 640)].indexed) {
    testWidgets('alur lengkap di layar ${ukuran.width.toInt()}x${ukuran.height.toInt()}', skip: _url.isEmpty, (tester) async {
      _t = tester;
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = ukuran;
      addTearDown(tester.view.reset);
      FlutterSecureStorage.setMockInitialValues({});
      // Tempat singgahan ubin peta.
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'), (_) async => Directory.systemTemp.path);
      HttpOverrides.global = _HanyaLokal();
      // Ubin peta sengaja diblokir; kesalahan lain tetap menggagalkan tes.
      final lapor = FlutterError.onError!;
      FlutterError.onError = (d) => '${d.exception}'.contains('Diblokir saat tes') ? null : lapor(d);
      final api = SempatApi(ApiClient(_url));
      SessionService.api = api;
      addTearDown(() {
        SessionService.api = null;
        SessionService.pengguna = null;
      });

      Future<Sesi> daftar(String peran, String nama, int nomor, double lat) async => (await tester.runAsync(() => api.daftar({
            'peran': peran,
            'nama': nama,
            'noHp': '8$n$nomor$awalan',
            'kataSandi': _sandi,
            if (peran == 'penjual') ...{'namaUsaha': 'Toko $nama $awalan$n', 'kategoriUsaha': 'UMKM Kuliner'},
            'alamat': {'alamat': 'Jl. Uji $nama, Medan, Sumatera Utara', 'detail': 'Pagar biru', 'lat': lat, 'lng': 98.65},
          })))!;
      final penjual = await daftar('penjual', 'Sari', 1, 3.57);
      final pembeli = await daftar('pembeli', 'Budi', 2, 3.58);
      final roti = 'Roti $awalan$n', sayur = 'Sayur $awalan$n';

      // Masuk lewat OTP.
      await tester.pumpWidget(const RepaintBoundary(key: ValueKey('foto'), child: SempatApp()));
      await _tunggu(3);
      SempatApp.navigator.currentState!.pushNamedAndRemoveUntil(AppRoutes.masuk, (_) => false);
      await _tunggu();
      await _isi(0, '08${n}1$awalan');
      await _isi(1, 'salah-sandi');
      await _tekan('Lanjutkan');
      await _sampai(find.text('Nomor handphone atau kata sandi salah'));
      await _isi(1, _sandi);
      await _tekan('Lanjutkan');
      await _sampai(find.textContaining('Kode kamu: '));
      // Isian layar sebelumnya masih ada selama perpindahan layar.
      await _tunggu();
      final kode = tester.widget<Text>(find.textContaining('Kode kamu: ')).data!.split(': ').last;
      await _foto('$n-01-otp');
      await _isi(0, kode);
      await _tekan('Masuk Sekarang');
      await _tekan('Mulai');
      await _sampai(find.text('Dampakmu Hari Ini'));
      expect(find.text('Sari'), findsOneWidget);
      expect(find.textContaining('Belum ada aktivitas'), findsOneWidget);
      await _foto('$n-02-beranda-penjual-kosong');

      Future<void> isiPangan({required bool donasi, required String nama, required String kategori}) async {
        await _buka(FormPanganScreen(donasi: donasi, initialPhoto: File(_fotoRoti).absolute.path));
        await _isi(0, nama);
        await _isi(1, '1,5');
        final baris = find.ancestor(of: find.text('Kebutuhan \nPokok'), matching: find.byType(Scrollable)).first;
        await tester.ensureVisible(baris);
        await tester.scrollUntilVisible(find.text(kategori), 80, scrollable: baris);
        await _tekan(kategori);
        await _foto('$n-03-form-${donasi ? 'donasi' : 'jual'}');
        await _tekan('Mulai Verifikasi');
        await _sampai(find.text('Hasil Verifikasi\nPangan'));
        expect(find.text('1,5kg'), findsOneWidget);
        await _foto('$n-04-hasil-${donasi ? 'donasi' : 'jual'}');
      }

      // Penjual menjual pangan dengan harga sendiri.
      await isiPangan(donasi: false, nama: roti, kategori: 'Roti & kue');
      await _tekan('Edit Harga');
      await _isi(0, '12000');
      await _foto('$n-05-ubah-harga');
      await _tekan('Ubah Harga');
      expect(find.text('Rp 12.000'), findsOneWidget);
      await _tekan('Ayo Salurkan');
      await _tekan('Periksa Pangan');
      await _sampai(find.text(roti));
      await _foto('$n-06-pangan-saya');
      await _tekan(roti);
      await _sampai(find.text('Belum ada Pembeli'));
      await _foto('$n-07-detail-aktif');

      // Pembeli mencari, memesan, dan mengirim pesan.
      await _sebagai(pembeli);
      await _sampai(find.text('Pangan Terdekat'));
      await _foto('$n-08-beranda-pembeli');
      await _tekan('Lihat Semua');
      await _isi(0, roti);
      await _tunggu(8);
      await _sampai(find.text(roti));
      await _foto('$n-09-cari');
      await tester.ensureVisible(find.text(roti).last);
      await tester.tap(find.text(roti).last);
      await _tunggu();
      await _sampai(find.text('Penyalur Pangan'));
      await _foto('$n-10-detail');
      await _tekan('Beli Pangan');
      await _tekan('Pesan Pangan');
      await _sampai(find.text('Pilih opsi pengiriman'));
      await _tekan('Diantarkan');
      await _tekan('Gosend');
      await _tekan('Tunai');
      await _foto('$n-11-transaksi');
      await _tekan('Pesan Pangan');
      await _sampai(find.text('Rp 21.000'));
      await _foto('$n-12-rincian');
      await _tekan('Lanjutkan');
      await _tekan('Lihat Pesanan');
      await _sampai(find.text(roti));
      await _foto('$n-13-pesanan');
      await _tekan(roti);
      await _sampai(find.text('Pesanan Sedang Disiapkan Oleh Penjual'));
      await _foto('$n-14-detail-pesanan');
      await _tekan('Lihat Detail');
      await _sampai(find.text('Menunggu Dikirim'));
      await _foto('$n-15-lacak');
      SempatApp.navigator.currentState!.pop();
      await _tunggu();
      await _tekan('Pesan');
      await _isi(0, 'Halo, sudah siap?');
      await tester.tap(find.bySemanticsLabel('Kirim'));
      await _tunggu();
      await _sampai(find.text('Halo, sudah siap?'));
      await _foto('$n-16-obrolan');

      // Penjual memproses.
      await _sebagai(penjual);
      await _sampai(find.text(roti));
      await _tekan(roti);
      await _sampai(find.text('Budi'));
      await _tekan('Pesan');
      await _sampai(find.text('Halo, sudah siap?'));
      SempatApp.navigator.currentState!.pop();
      await _tunggu();
      await _foto('$n-17-penjual-proses');
      await _tekan('Perbarui Status');
      await _tekan('Lanjutkan');
      await _sampai(find.text('Pesanan Diantar'));
      await _foto('$n-18-penjual-diantar');

      // Pembeli menerima.
      await _sebagai(pembeli);
      await _tekan('Pesanan');
      await _tekan(roti);
      await _foto('$n-19-perjalanan');
      await _tekan('Sudah Diterima');
      await _tekan('Ya, Sudah');
      await _tekan('Selesai');
      await _sampai(find.text(roti));
      await _tekan(roti);
      await _sampai(find.text('Pesanan Selesai'));
      await _foto('$n-20-selesai');

      // Pembeli mengajukan bantuan.
      await _buka(MintaBantuanScreen(initialPhoto: File(_fotoRoti).absolute.path));
      await _tekan('Ajukan Bantuan Pangan');
      await _sampai(find.text('Alasan membutuhkan bantuan wajib diisi'));
      await _isi(1, 'Keluarga kami butuh sayur minggu ini');
      await _tekan('Ajukan Bantuan Pangan');
      await _tekan('Lihat Status');
      await _sampai(find.text('Belum ada Bantuan Diterima'));
      await _foto('$n-21-bantuan-menunggu');

      // Penjual berdonasi ke pengajuan itu.
      await _sebagai(penjual);
      await _sampai(find.text(roti));
      await _foto('$n-22-beranda-penjual');
      await isiPangan(donasi: true, nama: sayur, kategori: 'Sayur & Buah');
      await _tekan('Ayo Donasikan');
      await _tekan('Pilih Penerima');
      await _sampai(find.text('Budi'));
      await _foto('$n-23-penerima');
      await tester.ensureVisible(find.text('Budi').first);
      await tester.tap(find.descendant(
          of: find.ancestor(of: find.text('Budi').first, matching: find.byType(Stack)).first, matching: find.text('Donasikan')));
      await _tunggu();
      await _tekan('Lihat Detail');
      await _sampai(find.text(sayur));
      await _foto('$n-24-donasi-proses');
      await _tekan(sayur);
      await _sampai(find.text('Budi'));
      await _foto('$n-25-detail-donasi');
      await _tekan('Perbarui Status');
      await _tekan('Lanjutkan');
      await _sampai(find.text('Donasi Diantar'));

      // Pembeli menerima bantuan, lalu melihat notifikasi dan mengubah profil.
      await _sebagai(pembeli);
      await _tekan('Pesanan');
      await _tekan('Bantuan');
      await _tekan(sayur);
      await _foto('$n-26-bantuan');
      await _tekan('Sudah Diterima');
      await _tekan('Ya, Sudah');
      await _tekan('Selesai');
      await _sampai(find.text(sayur));
      await _tekan('Profil');
      await _tekan('Nama Pengguna');
      await _isi(0, 'Budi Baru');
      await _foto('$n-27-ubah-nama');
      await _tekan('Simpan');
      await _sampai(find.text('Budi Baru'));
      await _foto('$n-28-profil');
      await _tekan('Log Out');
      await _foto('$n-29-keluar');

      // Tidak boleh ada pembaruan berkala yang tertinggal setelah layar ditutup.
      await tester.pumpWidget(const SizedBox());
      await _tunggu();
      // Koneksi HTTP menganggur ditutup sendiri setelah 15 detik.
      await tester.pump(const Duration(seconds: 16));
      FlutterError.onError = lapor;
    });
  }
}
