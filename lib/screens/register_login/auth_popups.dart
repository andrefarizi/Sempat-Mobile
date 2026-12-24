import 'package:flutter/material.dart';

import '../../utils/app_assets.dart';
import '../../widgets/popup/app_popup.dart';

/// Seluruh pop up pada alur masuk, daftar, dan lupa kata sandi.
abstract final class AuthPopups {
  static const dataBenar = AppPopup(
    image: AppAssets.popupDataBenar,
    title: 'Data Sudah Benar?',
    message: 'Pastikan data yang kamu masukkan sudah\nsesuai sebelum melanjutkan',
    cancelLabel: 'Periksa Lagi',
    confirmLabel: 'Ya, Sudah Benar',
  );
  static const batalDaftar = AppPopup(
    image: AppAssets.popupBatal,
    title: 'Batalkan Pendaftaran?',
    message: 'Data yang sudah kamu masukkan akan\nhilang jika kamu keluar sekarang.',
    cancelLabel: 'Kembali',
    confirmLabel: 'Ya, Batalkan',
  );
  static const batalMasuk = AppPopup(
    image: AppAssets.popupBatal,
    title: 'Batalkan Masuk?',
    message: 'Kamu yakin ingin membatalkan proses\nmasuk ke akun SEMPAT?',
    cancelLabel: 'Kembali',
    confirmLabel: 'Ya, Batalkan',
  );
  static const otpTerkirim = AppPopup(
    image: AppAssets.popupOtp,
    title: 'Kode Terkirim',
    message: 'Kode OTP sebelumnya akan diganti dengan kode\nbaru. Pastikan nomor HP kamu masih aktif',
    confirmLabel: 'Oke',
  );
  static const masukBerhasil = AppPopup(
    image: AppAssets.popupBerhasil,
    title: 'Berhasil Masuk!',
    message: 'Selamat datang kembali di SEMPAT. Yuk,\ntemukan pangan di sekitarmu.',
    confirmLabel: 'Mulai',
  );
  static const daftarBerhasil = AppPopup(
    image: AppAssets.popupDaftarBerhasil,
    title: 'Pendaftaran Berhasil!',
    message: 'Akun SEMPAT kamu sudah siap digunakan.\nYuk, mulai perjalananmu!',
    confirmLabel: 'Mulai',
  );
  static const sandiBerhasil = AppPopup(
    image: AppAssets.popupSandiBerhasil,
    title: 'Kata Sandi Berhasil Diubah',
    message: 'Kata sandimu telah diperbarui. Kamu bisa\nmasuk kembali ke akunmu',
    confirmLabel: 'Masuk',
  );

  static Future<bool> konfirmasiData(BuildContext context) => confirmPopup(context, dataBenar);
  static Future<bool> batalkanPendaftaran(BuildContext context) => confirmPopup(context, batalDaftar);
  static Future<bool> batalkanMasuk(BuildContext context) => confirmPopup(context, batalMasuk);
  static Future<bool> kodeTerkirim(BuildContext context) => confirmPopup(context, otpTerkirim);
  static Future<bool> berhasilMasuk(BuildContext context) => confirmPopup(context, masukBerhasil);
  static Future<bool> berhasilDaftar(BuildContext context) => confirmPopup(context, daftarBerhasil);
  static Future<bool> berhasilUbahSandi(BuildContext context) => confirmPopup(context, sandiBerhasil);
}
