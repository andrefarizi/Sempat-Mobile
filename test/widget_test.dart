import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sempat/main.dart';
import 'package:sempat/screens/onboarding/onboarding_screen.dart';
import 'package:sempat/screens/pembeli/pembeli_main_screen.dart';
import 'package:sempat/screens/penjual/jual_pangan/hasil_verifikasi_jual_screen.dart';
import 'package:sempat/screens/penjual/penjual_main_screen.dart';
import 'package:sempat/screens/penjual/verifikasi_loading_screen.dart';
import 'package:sempat/screens/register_login/masuk_screen.dart';
import 'package:sempat/widgets/common/design_scale.dart';
import 'package:sempat/widgets/navigation/nav_bars.dart';

import 'test_fonts.dart';

Future<void> _wait(WidgetTester tester, [int ms = 800]) async {
  for (var i = 0; i < ms ~/ 50; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Future<void> _tap(WidgetTester tester, String label) async {
  final target = find.text(label).last;
  await tester.ensureVisible(target);
  await tester.pump();
  await tester.tap(target);
  await _wait(tester);
}

/// Mengisi kotak isian ke-[i] di layar yang sedang tampil.
Future<void> _isi(WidgetTester tester, int i, String nilai) async {
  final kotak = find.byType(TextField).at(i);
  await tester.ensureVisible(kotak);
  await tester.enterText(kotak, nilai);
  await tester.pump();
}

Future<void> _start(WidgetTester tester) async {
  tester.view.devicePixelRatio = 2.625;
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.padding = const FakeViewPadding(top: 132, bottom: 63);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const SempatApp());
  await _wait(tester, 3500);
}

Future<void> _daftar(WidgetTester tester, String role, String submit) async {
  await _start(tester);
  expect(find.text('Setiap Pangan\nPunya Kesempatan'), findsOneWidget);
  await _tap(tester, 'Daftar/Buat Akun');
  await _tap(tester, role);
  await _tap(tester, 'Lanjutkan');
  expect(find.text('Daftar $role'), findsOneWidget);

  // Isian kosong ditolak, jadi masih di tahap 1.
  await _tap(tester, 'Lanjutkan');
  expect(find.text(submit), findsNothing);
  for (final (i, nilai) in ['Akun Uji', '81200000000', 'sandi-uji-1', 'sandi-uji-1'].indexed) {
    await _isi(tester, i, nilai);
  }
  await _tap(tester, 'Lanjutkan');
  if (role == 'Penjual') await _isi(tester, 0, 'Toko Uji');
  await _tap(tester, submit);
  expect(find.text('Ya, Sudah Benar'), findsNothing, reason: 'alamat belum dipilih');
  await _tap(tester, 'Pilih Lokasi');
  await _tap(tester, 'Konfirmasi');
  await _tap(tester, submit);
  await _tap(tester, 'Ya, Sudah Benar');
  await _tap(tester, 'Mulai');
}

void main() {
  setUpAll(loadAppFonts);
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  testWidgets('perkenalan hanya muncul sekali, sesudah itu langsung ke halaman masuk', (tester) async {
    await _start(tester);
    expect(find.byType(OnboardingScreen), findsOneWidget);
    await _tap(tester, 'Masuk');
    expect(find.bySemanticsLabel('Kembali'), findsOneWidget);

    // Aplikasi ditutup lalu dibuka lagi.
    await tester.pumpWidget(const SizedBox());
    await _start(tester);
    expect(find.byType(OnboardingScreen), findsNothing);
    expect(find.byType(MasukScreen), findsOneWidget);
    expect(find.bySemanticsLabel('Kembali'), findsNothing);
  });

  testWidgets('keluar akun kembali ke halaman masuk, bukan perkenalan', (tester) async {
    await _daftar(tester, 'Pembeli', 'Buat Akun');
    await _tap(tester, 'Profil');
    await _tap(tester, 'Log Out');
    await _tap(tester, 'Ya, Keluar');
    expect(find.byType(MasukScreen), findsOneWidget);
    expect(find.byType(OnboardingScreen), findsNothing);
  });

  testWidgets('pembeli mendaftar lalu sampai di beranda pembeli', (tester) async {
    await _daftar(tester, 'Pembeli', 'Buat Akun');
    expect(find.byType(PembeliMainScreen), findsOneWidget);
  });

  testWidgets('penjual mendaftar lalu menjual pangan sampai hasil verifikasi', (tester) async {
    await _daftar(tester, 'Penjual', 'Mulai Berjualan');
    expect(find.byType(PenjualMainScreen), findsOneWidget);

    await _tap(tester, 'Jual Pangan');
    await _tap(tester, 'Ambil Foto Pangan');
    await tester.tap(find.bySemanticsLabel('Ambil foto'));
    await _wait(tester);
    await _tap(tester, 'Lanjutkan');
    await _tap(tester, 'Mulai Verifikasi');
    expect(find.byType(VerifikasiLoadingScreen), findsNothing, reason: 'data pangan masih kosong');
    await _isi(tester, 0, 'Roti Tawar');
    await _isi(tester, 1, '1,5');
    await _tap(tester, 'Roti & kue');
    await _tap(tester, 'Mulai Verifikasi');
    await _wait(tester, 3000);
    expect(find.byType(HasilVerifikasiJualScreen), findsOneWidget);
  });

  testWidgets('ukuran UI tidak membesar di ponsel yang lebih lebar', (tester) async {
    final widths = <double>[];
    for (final width in [360.0, 411.0, 430.0]) {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 900);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(
        key: ValueKey(width),
        builder: (_, child) => DesignScale(child: child!),
        home: const PembeliMainScreen(),
      ));
      await _wait(tester, 100);
      final button = find.byType(TanyaYukButton);
      expect(tester.takeException(), isNull);
      widths.add(tester.getRect(find.descendant(of: button, matching: find.byType(DecoratedBox))).width);
    }
    for (final width in widths) {
      expect(width, closeTo(widths.first, .1), reason: '$widths');
      expect(width, lessThan(130));
    }
  });
}
