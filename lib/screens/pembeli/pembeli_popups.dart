import '../../utils/app_assets.dart';
import '../../widgets/popup/app_popup.dart';

/// Seluruh pop up pada alur pembeli.
abstract final class PembeliPopups {
  static const lokasiDitambah = AppPopup(
    image: AppAssets.popupLokasi,
    title: 'Lokasi Berhasil Ditambah',
    message: 'Lokasi baru kamu berhasiil ditambahkan\nyuk lanjut memesan pangan',
    confirmLabel: 'Lanjutkan',
  );
  static const pesananDibuat = AppPopup(
    image: AppAssets.popupDisalurkan,
    title: 'Pesanan Berhasil Dibuat!',
    message: 'Pesananmu sudah diterima dan sedang\nmenunggu konfirmasi dari penjual',
    cancelLabel: 'Kembali',
    confirmLabel: 'Lihat Pesanan',
  );

  // Minta bantuan
  static const batalPengajuan = AppPopup(
    image: AppAssets.popupBatal,
    title: 'Batalkan Pengajuan?',
    message: 'Kamu yakin ingin membatalkan pengajuan bantuan\npangan ? Data yang sudah diisi tidak akan disimpan',
    cancelLabel: 'Kembali',
    confirmLabel: 'Ya, Batalkan',
  );
  static const pengajuanDikirim = AppPopup(
    image: AppAssets.popupPenerima,
    title: 'Pengajuan Berhasil Dikirim!',
    message: 'Pengajuan bantuanmu sedang ditinjau. Kami akan\nmemberi tahu jika tersedia pangan yang sesuai',
    cancelLabel: 'Beranda',
    confirmLabel: 'Lihat Status',
  );

  // Pesanan & bantuan
  static const pesananDiterima = AppPopup(
    image: AppAssets.popupBatal,
    title: 'Pesanan Sudah Diterima?',
    message: 'Pastikan pangan sudah kamu terima dengan baik\nsebelum menyelesaikan pesanan.',
    cancelLabel: 'Belum',
    confirmLabel: 'Ya, Sudah',
  );
  static const bantuanDiterima = AppPopup(
    image: AppAssets.popupBatal,
    title: 'Bantuan Sudah Diterima?',
    message: 'Pastikan pangan sudah kamu terima dengan baik\nsebelum menyelesaikan pesanan.',
    cancelLabel: 'Belum',
    confirmLabel: 'Ya, Sudah',
  );
  static const pesananSelesai = AppPopup(
    image: AppAssets.popupBerhasil,
    title: 'Pesanan Berhasil Diselesaikan',
    message: 'Terima kasih sudah menggunakan SEMPAT',
    confirmLabel: 'Selesai',
    textShift: 16,
  );
  static const bantuanSelesai = AppPopup(
    image: AppAssets.popupBerhasil,
    title: 'Bantuuan Berhasil Diselesaikan',
    message: 'Bantuan pangan diterima. Pengajuan bantuan\nberikutnya dapat dilakukan kembali dalam 1–3 hari',
    confirmLabel: 'Selesai',
    textShift: 8,
    buttonShift: 8,
  );
}
