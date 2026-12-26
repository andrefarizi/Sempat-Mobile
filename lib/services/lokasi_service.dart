import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

/// Lokasi tidak bisa dibaca. [pesan] siap ditampilkan ke pengguna.
class LokasiError implements Exception {
  const LokasiError(this.pesan);

  final String pesan;
}

/// Membaca lokasi ponsel sekali, hanya saat diminta pengguna.
abstract final class LokasiService {
  static Future<LatLng> sekarang() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        throw const LokasiError('Lokasi ponselmu mati. Nyalakan dulu, lalu coba lagi.');
      }
      var izin = await Geolocator.checkPermission();
      if (izin == LocationPermission.denied) izin = await Geolocator.requestPermission();
      if (izin == LocationPermission.deniedForever) {
        throw const LokasiError('Izin lokasi ditolak. Aktifkan untuk SemPat di Pengaturan ponselmu.');
      }
      if (izin == LocationPermission.denied) {
        throw const LokasiError('Izin lokasi dibutuhkan untuk memakai lokasimu sekarang.');
      }
      final posisi = await _posisi();
      return LatLng(posisi.latitude, posisi.longitude);
    } on TimeoutException {
      throw const LokasiError('Lokasimu belum ditemukan. Coba di tempat yang lebih terbuka.');
    } on LocationServiceDisabledException {
      throw const LokasiError('Lokasi ponselmu mati. Nyalakan dulu, lalu coba lagi.');
    } on PermissionRequestInProgressException {
      throw const LokasiError('Jawab dulu permintaan izin lokasinya.');
    }
  }

  // Longgar karena pengguna mungkin sedang membaca tawaran akurasi lokasi dari Google.
  static const _batasWaktu = Duration(seconds: 30);

  static Future<Position> _posisi() async {
    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high, timeLimit: _batasWaktu),
      );
    } on LocationServiceDisabledException {
      // Di Android ini juga terjadi bila tawaran itu ditolak, padahal GPS-nya masih bisa dipakai.
      if (defaultTargetPlatform != TargetPlatform.android || !await Geolocator.isLocationServiceEnabled()) rethrow;
      return Geolocator.getCurrentPosition(
        locationSettings: AndroidSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: _batasWaktu,
          forceLocationManager: true,
        ),
      );
    }
  }
}
