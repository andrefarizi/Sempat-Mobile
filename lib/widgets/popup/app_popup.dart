import 'package:flutter/material.dart';

import '../../themes/app_colors.dart';
import '../../themes/app_shadows.dart';
import '../../themes/app_text_styles.dart';
import '../../utils/app_assets.dart';
import '../../utils/extensions.dart';
import '../common/app_button.dart';
import '../common/at.dart';
import 'loading_ring.dart';
import '../../services/api_client.dart';
import '../../services/sempat_api.dart';
import '../../services/session_service.dart';
import '../common/data_view.dart';

/// Kartu dasar pop up (#FEFFFF, r12, lebar 362).
class PopupCard extends StatelessWidget {
  const PopupCard({super.key, required this.height, required this.children, this.color = AppColors.sheet, this.radius = 12});

  final double height;
  final List<Widget> children;
  final Color color;
  final double radius;

  @override
  Widget build(BuildContext context) => Center(
        child: Material(
          type: MaterialType.transparency,
          child: Container(
            width: 362,
            height: height,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(radius),
              boxShadow: AppShadows.soft,
            ),
            child: Stack(children: children),
          ),
        ),
      );
}

/// Pop up ilustrasi 362x337 dengan satu atau dua tombol.
class AppPopup extends StatelessWidget {
  const AppPopup({
    super.key,
    required this.image,
    required this.title,
    required this.message,
    required this.confirmLabel,
    this.cancelLabel,
    this.buttonWidth = 144,
    this.textShift = 0,
    this.buttonShift = 0,
  });

  final String image;
  final String title;
  final String message;
  final String confirmLabel;
  final String? cancelLabel;

  /// Lebar tombol tunggal.
  final double buttonWidth;

  /// Geser teks / tombol ke bawah, untuk pesan satu baris.
  final double textShift;
  final double buttonShift;

  @override
  Widget build(BuildContext context) => PopupCard(
        height: 337,
        children: [
          At(21, 21,
              w: 320,
              h: 157,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: Image.asset(image, fit: BoxFit.cover),
              )),
          At(12, 186 + textShift, w: 338, child: Text(title, textAlign: TextAlign.center, maxLines: 1, style: AppText.bold(20))),
          At(12, 216 + textShift,
              w: 338,
              h: 46,
              child: Text(message, textAlign: TextAlign.center, maxLines: 2, style: AppText.book(14))),
          if (cancelLabel != null) ...[
            At(36, 272,
                child: AppButton.small(cancelLabel!,
                    style: AppButtonStyle.secondary, onTap: () => context.pop(false))),
            At(185, 272, child: AppButton.small(confirmLabel, onTap: () => context.pop(true))),
          ] else
            At(181 - buttonWidth / 2, 272 + buttonShift,
                child: AppButton.small(confirmLabel, width: buttonWidth, onTap: () => context.pop(true))),
        ],
      );
}

/// Pop up centang 362x259 setelah status berubah.
class StatusPopup extends StatelessWidget {
  const StatusPopup({super.key, required this.title, this.buttonLabel = 'Lanjutkan'});

  final String title;
  final String buttonLabel;

  @override
  Widget build(BuildContext context) => PopupCard(
        height: 259,
        children: [
          At(110, 15, w: 142, h: 127, child: Image.asset(AppAssets.statusCheck, fit: BoxFit.cover)),
          At(12, 142, w: 338, child: Text(title, textAlign: TextAlign.center, style: AppText.bold(20))),
          At(109, 185, child: AppButton.small(buttonLabel, width: 143, onTap: () => context.pop(true))),
        ],
      );
}

/// Pop up loading 362x188.
class LoadingPopup extends StatelessWidget {
  const LoadingPopup({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) => PopupCard(
        height: 188,
        children: [
          const At(132, 22, child: LoadingRing(size: 97)),
          At(12, 135, w: 338, child: Text(title, textAlign: TextAlign.center, style: AppText.bold(20))),
        ],
      );
}

/// Pop up loading 362x259 dengan keterangan (pencarian bantuan).
class SearchingPopup extends StatelessWidget {
  const SearchingPopup({super.key, required this.title, required this.message});

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) => PopupCard(
        height: 259,
        children: [
          const At(126, 40, child: LoadingRing()),
          At(20, 169, w: 322, child: Text(title, textAlign: TextAlign.center, style: AppText.bold(16, AppColors.black))),
          At(20, 199, w: 322, child: Text(message, textAlign: TextAlign.center, style: AppText.light(12, AppColors.black))),
        ],
      );
}

/// Menampilkan [popup] di atas halaman dengan latar gelap.
Future<T?> showSempatPopup<T>(BuildContext context, Widget popup, {bool dismissible = true}) => showGeneralDialog<T>(
      context: context,
      barrierDismissible: dismissible,
      barrierLabel: 'Tutup',
      barrierColor: Colors.black.withValues(alpha: .5),
      transitionDuration: const Duration(milliseconds: 180),
      // Naik di atas keyboard dan bisa digulir di layar pendek.
      pageBuilder: (context, _, _) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: Center(child: SingleChildScrollView(child: popup)),
      ),
      transitionBuilder: (_, animation, _, child) => FadeTransition(
        opacity: animation,
        child: ScaleTransition(scale: Tween(begin: .96, end: 1.0).animate(animation), child: child),
      ),
    );

/// Konfirmasi dua tombol, mengembalikan true bila disetujui.
Future<bool> confirmPopup(BuildContext context, AppPopup popup) async =>
    await showSempatPopup<bool>(context, popup) ?? false;

/// Menampilkan [loading] selama [aksi] dikirim ke server. Mengembalikan true bila
/// berhasil; bila gagal, alasannya ditampilkan.
///
/// Tanpa server, loading hanya tampil sesaat dan selalu berhasil.
Future<bool> kirimAksi(
  BuildContext context, {
  Widget loading = const LoadingPopup(title: 'Memproses...'),
  Duration wait = const Duration(milliseconds: 1500),
  required Future<void> Function(SempatApi api) aksi,
}) async {
  final navigator = Navigator.of(context, rootNavigator: true);
  final api = SessionService.api;
  final popup = showSempatPopup<void>(context, PopScope(canPop: false, child: loading), dismissible: false);
  String? gagal;
  if (api == null) {
    await Future<void>.delayed(wait);
  } else {
    try {
      await aksi(api);
    } on ApiError catch (e) {
      gagal = e.pesan;
    }
  }
  // Sesi yang habis sudah menutup semua layar, termasuk pop up ini.
  if (!context.mounted || !navigator.mounted) return false;
  navigator.pop();
  await popup;
  if (!context.mounted) return false;
  if (gagal != null) beriPesan(context, gagal);
  return gagal == null;
}

/// [kirimAksi] yang diakhiri pop up [result] bila berhasil.
Future<bool> showStatusUpdate(
  BuildContext context, {
  required Widget loading,
  required Widget result,
  Duration wait = const Duration(milliseconds: 1500),
  required Future<void> Function(SempatApi api) aksi,
}) async {
  final berhasil = await kirimAksi(context, loading: loading, wait: wait, aksi: aksi);
  if (berhasil && context.mounted) await showSempatPopup<bool>(context, result, dismissible: false);
  return berhasil;
}
