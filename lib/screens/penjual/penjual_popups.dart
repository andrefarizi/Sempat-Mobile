import 'package:flutter/material.dart';

import '../../utils/app_assets.dart';
import '../../widgets/popup/app_popup.dart';

/// Seluruh pop up pada alur penjual.
abstract final class PenjualPopups {
  // Jual pangan
  static const batalPenjualan = AppPopup(
    image: AppAssets.popupBatal,
    title: 'Batalkan Penjualan?',
    message: 'Data pangan yang sudah kamu isi akan\nhilang jika proses ini dibatalkan',
    cancelLabel: 'Kembali',
    confirmLabel: 'Ya, Batalkan',
  );
  static const berhasilDisalurkan = AppPopup(
    image: AppAssets.popupDisalurkan,
    title: 'Pangan Berhasil Disalurkan!',
    message: 'Panganmu kini tersedia dan siap ditemukan\noleh pembeli di sekitar',
    cancelLabel: 'Kembali',
    confirmLabel: 'Periksa Pangan',
  );

  // Donasi pangan
  static const batalDonasiForm = AppPopup(
    image: AppAssets.popupBatal,
    title: 'Batalkan Donasi?',
    message: 'Pangan ini belum didonasikan. Yakin ingin\nmembatalkan proses donasi?',
    cancelLabel: 'Kembali',
    confirmLabel: 'Ya, Batalkan',
  );
  static const berhasilDidonasikan = AppPopup(
    image: AppAssets.popupDisalurkan,
    title: 'Pangan Berhasil Disalurkan!',
    message: 'Panganmu kini tersedia dan siap\ndidonasikan',
    cancelLabel: 'Beranda',
    confirmLabel: 'Pilih Penerima',
  );
  static const keluarPenerima = AppPopup(
    image: AppAssets.popupPenerima,
    title: 'Keluar dari Pilihan Penerima?',
    message: 'Kamu bisa memilih penerima yang ingin kamu\ndonasikan nanti. Data panganmu tetap tersimpan',
    cancelLabel: 'Keluar',
    confirmLabel: 'Pilih Penerima',
  );
  static const donasiDisalurkan = AppPopup(
    image: AppAssets.popupDonasi,
    title: 'Donasi Berhasil Disalurkan!',
    message: 'Terima kasih sudah memberi kesempatan pada\npangan untuk bermanfaat kembali',
    confirmLabel: 'Lihat Detail',
  );

  // Pangan saya
  static const batalPesanan = AppPopup(
    image: AppAssets.popupBatal,
    title: 'Batalkan Pesanan',
    message: 'Pangan ini tidak akan lagi tersedia untuk\npembeli setelah pesanan dibatalkan.',
    cancelLabel: 'Kembali',
    confirmLabel: 'Ya, Batalkan',
  );
  static const pesananDibatalkan = AppPopup(
    image: AppAssets.popupDibatalkan,
    title: 'Pesanan Anda Dibatalkan',
    message: 'Pesanan telah dibatalkan dan pangan tidak lagi\ntersedia untuk pembeli',
    confirmLabel: 'Kembali ke Pangan Saya',
    buttonWidth: 224,
  );
  static const batalDonasi = AppPopup(
    image: AppAssets.popupBatal,
    title: 'Batalkan Donasi',
    message: 'Kamu yakin ingin membatalkan donasi pangan ini?\nPangan tidak akan lagi disalurkan kepada penerima',
    cancelLabel: 'Kembali',
    confirmLabel: 'Ya, Batalkan',
  );
  static const donasiDibatalkan = AppPopup(
    image: AppAssets.popupDibatalkan,
    title: 'Donasi Berhasil Dibatalkan',
    message: 'Donasi telah dibatalkan dan pangan tidak lagi\ntersedia untuk penerima',
    confirmLabel: 'Kembali ke Pangan Saya',
    buttonWidth: 224,
  );

  // Profil
  static const gantiAlamat = AppPopup(
    image: AppAssets.popupGantiAlamat,
    title: 'Ganti Alamat?',
    message: 'Perbarui alamat usaha yang digunakan untuk\npengambilan dan pengantaran pangan.',
    cancelLabel: 'Batal',
    confirmLabel: 'Ya, Ganti',
  );

  static Future<bool> confirm(BuildContext context, AppPopup popup) => confirmPopup(context, popup);
}
