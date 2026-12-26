import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../models/bantuan.dart';
import '../models/pengguna.dart';
import '../models/user_role.dart';
import 'api_client.dart';
import 'sempat_api.dart';

export '../models/bantuan.dart' show StatusBantuan;

/// Sesi pengguna dan sambungan ke server.
abstract final class SessionService {
  static const _kunci = 'sesi_sempat';
  static const _simpanan = FlutterSecureStorage();

  /// Sambungan ke server. Null berarti mode contoh: layar memakai data dari desain.
  static SempatApi? api;
  static Pengguna? pengguna;

  /// Peran terakhir yang dipilih saat mendaftar, menentukan beranda setelah masuk.
  static UserRole role = UserRole.pembeli;

  /// Tahap pengajuan bantuan pada mode contoh.
  static StatusBantuan bantuan = StatusBantuan.belumAda;

  static void hubungkan(String url, {required void Function() onSesiHabis}) {
    final client = ApiClient(url);
    client.onSesiHabis = () {
      hapus();
      onSesiHabis();
    };
    api = SempatApi(client);
  }

  static Future<void> simpan(Sesi sesi) async {
    api!.client.token = sesi.token;
    await perbarui(sesi.pengguna);
  }

  /// Menyimpan data akun terbaru, misalnya setelah nama atau alamat berubah.
  static Future<void> perbarui(Pengguna baru) async {
    pengguna = baru;
    role = baru.role;
    try {
      await _simpanan.write(key: _kunci, value: jsonEncode({'token': api!.client.token, 'pengguna': baru.toJson()}));
    } on PlatformException {
      // Penyimpanan aman tidak tersedia: sesi hanya bertahan sampai aplikasi ditutup.
    }
  }

  /// Memuat sesi tersimpan. Mengembalikan true bila pengguna masih masuk.
  static Future<bool> pulihkan() async {
    final api = SessionService.api;
    if (api == null) return false;
    try {
      final isi = await _simpanan.read(key: _kunci);
      if (isi == null) return false;
      final j = jsonDecode(isi) as Json;
      api.client.token = j['token'] as String;
      pengguna = Pengguna.fromJson(j['pengguna'] as Json);
      role = pengguna!.role;
    } on Exception {
      // Simpanan rusak atau tidak terbaca, misalnya setelah pindah ponsel.
      await hapus();
      return false;
    }
    try {
      await perbarui(await api.saya());
    } on ApiError catch (e) {
      // Tanpa koneksi, tetap masuk memakai data terakhir.
      if (e.status == 401) return false;
    }
    return true;
  }

  /// True hanya saat aplikasi dibuka pertama kali, untuk menampilkan perkenalan.
  static Future<bool> pertamaKali() async {
    const kunci = 'sudah_perkenalan';
    try {
      if (await _simpanan.read(key: kunci) != null) return false;
      await _simpanan.write(key: kunci, value: '1');
      return true;
    } on PlatformException {
      // Tidak bisa diingat: langsung ke halaman masuk supaya perkenalan tidak muncul terus.
      return false;
    }
  }

  static Future<void> hapus() async {
    api?.client.token = null;
    pengguna = null;
    try {
      await _simpanan.delete(key: _kunci);
    } on PlatformException {
      // Tidak ada yang perlu dihapus.
    }
  }

  static Future<void> keluar() async {
    try {
      await api?.keluar();
    } on ApiError {
      // Sesi di ponsel tetap dihapus walau server tidak terjangkau.
    }
    await hapus();
  }
}
