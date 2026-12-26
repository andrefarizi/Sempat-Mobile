import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:latlong2/latlong.dart';
import 'package:sempat/models/pesanan.dart';
import 'package:sempat/screens/shared/pilih_alamat_screen.dart';
import 'package:sempat/services/api_client.dart';
import 'package:sempat/services/sempat_api.dart';
import 'package:sempat/services/session_service.dart';
import 'package:sempat/widgets/common/design_scale.dart';
import 'package:sempat/widgets/map/peta_pesanan.dart';

import 'test_fonts.dart';

/// GPS tiruan.
class _Gps extends GeolocatorPlatform {
  _Gps({this.nyala = true, required this.izin, this.jawaban = LocationPermission.denied, this.tolakAkurasi = false});

  final bool nyala;
  final LocationPermission izin;
  final LocationPermission jawaban;

  /// Pengguna menolak tawaran akurasi lokasi dari Google.
  final bool tolakAkurasi;

  @override
  Future<bool> isLocationServiceEnabled() async => nyala;
  @override
  Future<LocationPermission> checkPermission() async => izin;
  @override
  Future<LocationPermission> requestPermission() async => jawaban;
  @override
  Future<Position> getCurrentPosition({LocationSettings? locationSettings}) async {
    if (tolakAkurasi && locationSettings is! AndroidSettings) throw const LocationServiceDisabledException();
    return Position(
      latitude: 3.5659,
      longitude: 98.6559,
      timestamp: DateTime(2026),
      accuracy: 5,
      altitude: 0,
      altitudeAccuracy: 0,
      heading: 0,
      headingAccuracy: 0,
      speed: 0,
      speedAccuracy: 0,
    );
  }
}

final _pesanan = Pesanan.fromJson({
  'id': 7,
  'jenis': 'pembelian',
  'status': 'dikirim',
  'pangan': {
    'id': 1,
    'nama': 'Roti',
    'kategori': 'roti_kue',
    'beratGram': 250,
    'foto': '/a.jpg',
    'harga': 15000,
    'layak': true,
    'status': 'dipesan',
    'tujuan': 'jual',
    'masaTahanHari': 2,
    'rekomendasiHarga': 15000,
    'penjual': 'Toko',
    'jarakKm': 1.1,
  },
  'pengiriman': 'antar',
  'total': 24000,
  'penjual': {'nama': 'Toko', 'lat': 3.57, 'lng': 98.63},
  'pembeli': {'nama': 'Budi', 'lat': 3.5659, 'lng': 98.6559},
  'dibuatPada': '2026-12-25T00:00:00Z',
}, urlFoto: (f) => f);

void _pakaiServer(Map<String, (int, Object)> jawaban) {
  SessionService.api = SempatApi(
    ApiClient(
      'http://uji',
      client: MockClient((req) async {
        final (kode, isi) = jawaban[req.url.path]!;
        return http.Response(jsonEncode(isi), kode);
      }),
    ),
  );
}

Future<void> _tampil(WidgetTester tester, Widget layar) async {
  // Gambar peta tidak diunduh saat tes; kesalahan lain tetap menggagalkan tes.
  final lapor = FlutterError.onError!;
  FlutterError.onError = (d) => d.library == 'image resource service' ? null : lapor(d);
  addTearDown(() => FlutterError.onError = lapor);
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(411, 914);
  addTearDown(tester.view.reset);
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    const MethodChannel('plugins.flutter.io/path_provider'),
    (_) async => Directory.systemTemp.path,
  );
  await tester.pumpWidget(
    MaterialApp(
      builder: (_, child) => DesignScale(child: child!),
      home: layar,
    ),
  );
}

Polyline _garis(WidgetTester tester) =>
    tester.widget<PolylineLayer>(find.byWidgetPredicate((w) => w is PolylineLayer)).polylines.single;

void main() {
  setUpAll(loadAppFonts);
  tearDown(() => SessionService.api = null);

  testWidgets('garis pesanan mengikuti jalan setelah rutenya datang', (tester) async {
    const rute = [
      [3.57, 98.63],
      [3.60, 98.64],
      [3.5659, 98.6559],
    ];
    _pakaiServer({
      '/pesanan/7/rute': (200, {'titik': rute}),
    });
    await _tampil(tester, Scaffold(body: PetaPesanan(pesanan: _pesanan)));
    expect(_garis(tester).points, hasLength(2));
    await tester.pump(const Duration(milliseconds: 100));
    expect(_garis(tester).points, [for (final [lat, lng] in rute) LatLng(lat, lng)]);
    expect(_garis(tester).pattern, const StrokePattern.solid());

    // Belokan terjauh ikut terlihat.
    final kamera = MapCamera.of(tester.element(find.byType(MarkerLayer)));
    expect(kamera.visibleBounds.contains(const LatLng(3.60, 98.64)), isTrue);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('garis lurus dipakai bila rute gangguan', (tester) async {
    _pakaiServer({
      '/pesanan/7/rute': (503, {'pesan': 'Rute jalan belum tersedia'}),
    });
    await _tampil(tester, Scaffold(body: PetaPesanan(pesanan: _pesanan)));
    await tester.pump(const Duration(milliseconds: 100));
    expect(_garis(tester).points, hasLength(2));
    await tester.pumpWidget(const SizedBox());
  });

  for (final tolakAkurasi in [false, true]) {
    testWidgets(
      'tombol GPS memindahkan pin dan membaca alamatnya${tolakAkurasi ? ' walau akurasi Google ditolak' : ''}',
      (tester) async {
        GeolocatorPlatform.instance = _Gps(
          izin: LocationPermission.denied,
          jawaban: LocationPermission.whileInUse,
          tolakAkurasi: tolakAkurasi,
        );
        _pakaiServer({
          '/peta/titik': (200, {'alamat': 'Jl. Dr. Mansyur, Medan', 'lat': 3.5659, 'lng': 98.6559}),
        });
        await _tampil(tester, const PilihAlamatScreen());
        await tester.tap(find.bySemanticsLabel('Pakai lokasi saya sekarang'));
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        await tester.pump(const Duration(milliseconds: 100));
        expect(find.text('Jl. Dr. Mansyur, Medan'), findsOneWidget);
        final pusat = MapCamera.of(tester.element(find.byType(TileLayer))).center;
        expect(pusat.latitude, closeTo(3.5659, 1e-4));
        expect(pusat.longitude, closeTo(98.6559, 1e-4));
        await tester.pumpWidget(const SizedBox());
      },
    );
  }

  for (final (nama, gps, pesan) in [
    ('izin ditolak', _Gps(izin: LocationPermission.denied), 'Izin lokasi dibutuhkan'),
    ('izin ditolak permanen', _Gps(izin: LocationPermission.deniedForever), 'Izin lokasi ditolak'),
    ('lokasi ponsel mati', _Gps(nyala: false, izin: LocationPermission.whileInUse), 'Lokasi ponselmu mati'),
  ]) {
    testWidgets('tombol GPS memberi tahu bila $nama', (tester) async {
      GeolocatorPlatform.instance = gps;
      _pakaiServer({});
      await _tampil(tester, const PilihAlamatScreen());
      await tester.tap(find.bySemanticsLabel('Pakai lokasi saya sekarang'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.textContaining(pesan), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 4));
    });
  }
}
