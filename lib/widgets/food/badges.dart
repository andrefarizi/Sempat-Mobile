import 'package:flutter/material.dart';

import '../../models/pangan.dart';
import '../../themes/app_colors.dart';
import '../../themes/app_text_styles.dart';
import '../../utils/app_assets.dart';
import '../common/sempat_icon.dart';

/// Pita status di sudut kanan atas kartu (r12, sudut kiri bawah siku).
class StatusRibbon extends StatelessWidget {
  const StatusRibbon(this.label, {super.key, required this.color, this.width = 112, this.radius});

  factory StatusRibbon.of(StatusPangan status, {double? width, Color? color, bool pill = false}) {
    final (label, base) = switch (status) {
      StatusPangan.aktif => ('Aktif', AppColors.primary),
      StatusPangan.proses => ('Proses', AppColors.process),
      StatusPangan.terjual => ('Terjual', AppColors.secondary),
      StatusPangan.didonasikan => ('Didonasikan', AppColors.primary),
      StatusPangan.dijual => ('Dijual', AppColors.onSale),
      StatusPangan.pengantaran => ('Pengantaran', AppColors.secondary),
      StatusPangan.siapDiambil => ('Siap', AppColors.secondary),
      StatusPangan.selesai => ('Selesai', AppColors.primary),
    };
    return StatusRibbon(label, color: color ?? base, width: width ?? 112, radius: pill ? BorderRadius.circular(24) : null);
  }

  final String label;
  final Color color;
  final double width;
  final BorderRadius? radius;

  static const ribbonRadius = BorderRadius.only(
    topLeft: Radius.circular(12),
    topRight: Radius.circular(12),
    bottomLeft: Radius.circular(12),
  );

  @override
  Widget build(BuildContext context) => Container(
        width: width,
        height: 34,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: color, borderRadius: radius ?? ribbonRadius),
        child: Text(label, maxLines: 1, softWrap: false, style: AppText.bold(16, Colors.white)),
      );
}

/// Pita jarak oranye 90x34, contoh "1.5 Km".
class DistanceBadge extends StatelessWidget {
  const DistanceBadge(this.jarak, {super.key, this.rounded = false});

  final String jarak;
  final bool rounded;

  @override
  Widget build(BuildContext context) => Container(
        width: 90,
        height: 34,
        padding: const EdgeInsets.only(left: 10),
        decoration: BoxDecoration(
          color: AppColors.secondary,
          borderRadius: rounded ? BorderRadius.circular(12) : StatusRibbon.ribbonRadius,
        ),
        child: Row(
          children: [
            const SempatIcon(AppIcons.location, color: AppColors.background),
            Text.rich(
              TextSpan(children: [
                TextSpan(text: jarak, style: AppText.bold(16, Colors.white)),
                TextSpan(text: ' Km', style: AppText.book(14, Colors.white)),
              ]),
              maxLines: 1,
              softWrap: false,
            ),
          ],
        ),
      );
}

/// Label "Layak" atau "Tidak Layak" 102x21.
class LayakBadge extends StatelessWidget {
  const LayakBadge({super.key, this.layak = true});

  final bool layak;

  @override
  Widget build(BuildContext context) => Container(
        width: 102,
        height: 21,
        alignment: Alignment.center,
        decoration:
            BoxDecoration(color: layak ? AppColors.badge : AppColors.secondarySoft, borderRadius: BorderRadius.circular(6)),
        child: Text(layak ? 'Layak' : 'Tidak Layak',
            style: AppText.bold(14, layak ? AppColors.primaryDark : AppColors.danger)),
      );
}
