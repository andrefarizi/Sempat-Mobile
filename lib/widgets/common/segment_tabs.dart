import 'package:flutter/material.dart';

import '../../themes/app_colors.dart';
import '../../themes/app_text_styles.dart';
import 'at.dart';
import '../../utils/extensions.dart';

/// Filter bergaris bawah: Aktif / Proses / Selesai.
class SegmentTabs extends StatelessWidget {
  const SegmentTabs({
    super.key,
    required this.labels,
    required this.index,
    required this.onChanged,
    required this.width,
    required this.itemWidth,
    this.activeColor = AppColors.badge,
    this.activeRadius = const BorderRadius.vertical(top: Radius.circular(6)),
  });

  final List<String> labels;
  final int index;
  final ValueChanged<int> onChanged;
  final double width;
  final double itemWidth;
  final Color activeColor;
  final BorderRadius activeRadius;

  @override
  Widget build(BuildContext context) => Container(
        width: context.fluid(width),
        height: 22,
        decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.textMuted))),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (final (i, label) in labels.indexed)
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onChanged(i),
                child: Container(
                  width: context.fluid(itemWidth, 1 / labels.length),
                  height: 21,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: i == index ? activeColor : null, borderRadius: activeRadius),
                  child: Text(
                    label,
                    style: AppText.bold(14, i == index ? AppColors.primaryDark : AppColors.textSoft),
                  ),
                ),
              ),
          ],
        ),
      );
}

/// Dua tab map besar di atas halaman (Penjualan/Donasi, Pembelian/Bantuan).
/// Tab aktif lebih tinggi daripada tab lainnya.
class FolderTabs extends StatelessWidget {
  const FolderTabs({
    super.key,
    required this.labels,
    required this.index,
    required this.onChanged,
    required this.offsets,
  });

  final List<String> labels;
  final int index;
  final ValueChanged<int> onChanged;

  /// Posisi kiri-atas tiap tab dari atas frame.
  final List<Offset> offsets;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 130,
        width: double.infinity,
        child: Stack(
          children: [
            for (final (i, label) in labels.indexed)
              At(
                offsets[i].dx,
                offsets[i].dy,
                w: 175,
                pin: .5 * i,
                grow: .5,
                h: 50,
                child: GestureDetector(
                  onTap: () => onChanged(i),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: i == index ? AppColors.primary : AppColors.field,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Text(
                        label,
                        textAlign: TextAlign.center,
                        style: AppText.bold(20, AppColors.background),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
}
