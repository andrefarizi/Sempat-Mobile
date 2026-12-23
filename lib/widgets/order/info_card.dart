import 'package:flutter/material.dart';

import '../../themes/app_colors.dart';
import '../../themes/app_shadows.dart';
import '../../themes/app_text_styles.dart';
import '../common/at.dart';
import '../food/badges.dart';
import '../../utils/extensions.dart';

/// Kartu putih r24 dengan bayangan lembut, dasar semua kartu informasi.
class SectionCard extends StatelessWidget {
  const SectionCard({super.key, required this.height, required this.children, this.width = 362, this.radius = 24});

  final double width;
  final double height;
  final double radius;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
        width: context.fluid(width),
        height: height,
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(radius),
          boxShadow: AppShadows.infoCard,
        ),
        child: Stack(children: children),
      );
}

/// Satu baris label - nilai pada [InfoCard].
class InfoRow {
  const InfoRow(this.label, this.value, {this.gap = 40}) : layak = true;

  /// Baris "Status Konsumsi" dengan label Layak.
  const InfoRow.layak([this.layak = true])
      : label = 'Status Konsumsi',
        value = null,
        gap = 39;

  final String label;
  final String? value;
  final bool layak;

  /// Jarak ke baris berikutnya.
  final double gap;
}

/// Kartu berisi daftar [InfoRow].
class InfoCard extends StatelessWidget {
  const InfoCard({super.key, required this.rows, required this.height, this.width = 362, this.top = 17});

  final List<InfoRow> rows;
  final double height;
  final double width;
  final double top;

  @override
  Widget build(BuildContext context) =>
      SectionCard(width: width, height: height, children: infoRowWidgets(rows, top: top, left: 12, right: 12));
}

/// Menyusun baris info sebagai anak [Stack].
List<Widget> infoRowWidgets(List<InfoRow> rows, {required double top, required double left, required double right}) {
  final children = <Widget>[];
  var y = top;
  for (final row in rows) {
    children.add(At(left, y, child: Text(row.label, style: AppText.book(14, AppColors.black))));
    children.add(
      Positioned(
        right: right,
        top: row.value == null ? y : y - 2,
        left: left + 120,
        child: Align(
          alignment: Alignment.topRight,
          child: row.value == null
              ? LayakBadge(layak: row.layak)
              : Text(row.value!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right,
                  style: AppText.bold(16, AppColors.black)),
        ),
      ),
    );
    y += row.gap;
  }
  return children;
}
