import 'package:flutter/material.dart';

import '../../themes/app_colors.dart';
import '../../themes/app_shadows.dart';
import '../../themes/app_text_styles.dart';
import '../../utils/app_assets.dart';
import '../common/at.dart';

/// Daftar kategori 120x140 yang digeser ke samping.
class CategoryList extends StatelessWidget {
  const CategoryList({super.key, this.selected, this.onSelected, this.padding = 20});

  final int? selected;

  /// Urutannya mengikuti `KategoriPangan`.
  final ValueChanged<int>? onSelected;
  final double padding;

  static const labels = ['Kebutuhan \nPokok', 'Sayur & Buah', 'Makanan Siap Saji', 'Roti & kue', 'Lainnya'];
  static const _images = [
    Rect.fromLTWH(29, 10, 58, 60),
    Rect.fromLTWH(26, 20, 68, 64),
    Rect.fromLTWH(34, 20, 52, 53),
    Rect.fromLTWH(27, 30, 66, 55),
    Rect.fromLTWH(27, 30, 66, 55),
  ];
  static const _labelTops = [79.0, 88.0, 77.0, 89.0, 89.0];

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 140,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          padding: EdgeInsets.symmetric(horizontal: padding),
          itemCount: labels.length,
          separatorBuilder: (_, _) => const SizedBox(width: 11),
          itemBuilder: (_, i) => _item(i),
        ),
      );

  Widget _item(int i) {
    final active = selected == i;
    final image = _images[i];
    return GestureDetector(
      onTap: onSelected == null ? null : () => onSelected!(i),
      child: Container(
        width: 120,
        decoration: BoxDecoration(
          color: active ? AppColors.primaryLight : Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: AppShadows.category,
        ),
        foregroundDecoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.primary, width: active ? 2.5 : 1),
        ),
        child: Stack(
          children: [
            Positioned.fromRect(
              rect: image,
              child: Image.asset(
                AppAssets.kategori(i + 1),
                fit: BoxFit.cover,
                color: active ? AppColors.primaryLight : null,
                colorBlendMode: BlendMode.multiply,
              ),
            ),
            At(15, _labelTops[i],
                w: 90,
                child: Text(labels[i], textAlign: TextAlign.center, style: AppText.light(14, AppColors.black))),
          ],
        ),
      ),
    );
  }
}
