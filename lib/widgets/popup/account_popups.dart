import '../../utils/app_assets.dart';
import 'app_popup.dart';

/// Pop up akun yang dipakai penjual dan pembeli.
abstract final class AccountPopups {
  static const keluarAkun = AppPopup(
    image: AppAssets.popupLogout,
    title: 'Keluar dari Akun?',
    message: 'Kamu yakin ingin keluar dari akun SEMPAT?',
    cancelLabel: 'Batal',
    confirmLabel: 'Ya, Keluar',
    textShift: 13,
  );
}
