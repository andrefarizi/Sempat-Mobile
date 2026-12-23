import 'package:flutter/material.dart';

import '../../themes/app_colors.dart';
import '../../themes/app_text_styles.dart';
import '../../utils/app_assets.dart';
import '../common/at.dart';
import '../common/sempat_icon.dart';

/// Tiga langkah status pesanan. [step] = jumlah langkah yang sudah tercapai (1-3).
class StatusStepper extends StatelessWidget {
  const StatusStepper({super.key, required this.step, this.delivery = true, this.boldCurrent = false, this.dimLastLine = false});

  final int step;

  /// true: "Dalam Perjalanan" (motor), false: "Siap Diambil" (toko).
  final bool delivery;

  /// Label langkah kedua ditebalkan ketika sedang berjalan.
  final bool boldCurrent;

  /// Garis terakhir tetap abu-abu walau pesanan selesai (detail pembeli).
  final bool dimLastLine;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 90,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            At(71, 35, w: 96, pin: .13, grow: .37, child: _line(96, done: step >= 2, fading: step == 1, end: AppColors.line)),
            At(209, 35,
                w: 90,
                pin: .5,
                grow: .37,
                child: _line(90, done: step >= 3 && !dimLastLine, fading: step == 2 && !delivery, end: const Color(0xFF737373))),
            At(27, 13, pin: .13, child: _circle(AppIcons.pack, 24, true, iconColor: AppColors.primaryDeep)),
            At(166, 13,
                pin: .5,
                child: _circle(delivery ? AppIcons.motorcycle : AppIcons.shop, delivery ? 20 : 24, step >= 2)),
            At(297, 12, pin: .87, child: _circle(AppIcons.pack, 24, step >= 3)),
            _label(49, .13, 'Disiapkan', true, bold: true),
            _label(188, .5, delivery ? 'Dalam Perjalanan' : 'Siap Diambil', step >= 2, bold: boldCurrent && step == 2),
            _label(319.5, .87, 'Selesai', step >= 3),
          ],
        ),
      );

  Widget _label(double center, double pin, String text, bool active, {bool bold = false}) {
    final color = active ? AppColors.primary : AppColors.textMuted;
    return At(center - 65, 63,
        w: 130,
        pin: pin,
        child: Text(text,
            textAlign: TextAlign.center,
            maxLines: 1,
            style: bold ? AppText.bold(14, color) : AppText.book(14, color)));
  }

  Widget _circle(String icon, double size, bool active, {Color? iconColor}) {
    final color = active ? AppColors.primary : AppColors.textMuted;
    return Container(
      width: 45,
      height: 45,
      alignment: Alignment.center,
      decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: color, width: 3)),
      child: SempatIcon(icon, size: size, height: icon == AppIcons.motorcycle ? 16 : size, color: iconColor ?? color),
    );
  }

  Widget _line(double width, {required bool done, required bool fading, required Color end}) => Container(
        width: width,
        height: 5,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: done
                ? const [AppColors.primary, AppColors.primary]
                : fading
                    ? [AppColors.primary, end]
                    : const [AppColors.line, AppColors.line],
          ),
        ),
      );
}

/// Teks di antara dua garis, contoh "Sesi Pesan Berakhir".
class DividerLabel extends StatelessWidget {
  const DividerLabel(this.label, {super.key, this.lineWidth = 112, this.color = AppColors.black, this.gap = 11});

  final String label;
  final double lineWidth;
  final Color color;

  /// Jarak teks ke garis.
  final double gap;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(child: Container(width: lineWidth, height: 1, color: AppColors.textMuted)),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: gap),
            child: Text(label, style: AppText.book(14, color)),
          ),
          Flexible(child: Container(width: lineWidth, height: 1, color: AppColors.textMuted)),
        ],
      );
}
