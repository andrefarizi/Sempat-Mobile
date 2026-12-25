import 'package:flutter/material.dart';

import '../../../themes/app_colors.dart';
import '../../../themes/app_shadows.dart';
import '../../../themes/app_text_styles.dart';
import '../../../utils/app_assets.dart';
import '../../../widgets/common/at.dart';
import '../../../utils/extensions.dart';

/// Pilihan Ambil Sendiri / Diantarkan beserta daftar kurir.
class OpsiPengiriman extends StatelessWidget {
  const OpsiPengiriman({
    super.key,
    required this.antar,
    required this.kurirDipilih,
    required this.onAntarChanged,
    required this.onKurirChanged,
  });

  /// null: belum dipilih.
  final bool? antar;
  final int? kurirDipilih;
  final ValueChanged<bool> onAntarChanged;
  final ValueChanged<int> onKurirChanged;

  static const kurir = [
    (AppAssets.kurirShopee, 'Shopee Express'),
    (AppAssets.kurirGosend, 'Gosend'),
    (AppAssets.kurirGrab, 'Grab Express'),
  ];

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Opsi Pengiriman', style: AppText.bold(18)),
          const SizedBox(height: 12),
          SizedBox(
            width: context.fluid(365),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _option(context, AppAssets.kirimAmbil, 'Ambil Sendiri', antar == false, () => onAntarChanged(false)),
                _option(context, AppAssets.kirimAntar, 'Diantarkan', antar ?? false, () => onAntarChanged(true)),
              ],
            ),
          ),
          if (antar ?? false) ...[const SizedBox(height: 25), _kurirList(context)],
        ],
      );

  Widget _option(BuildContext context, String image, String label, bool selected, VoidCallback onTap) => GestureDetector(
        onTap: onTap,
        child: Container(
          width: context.fluid(175, .5),
          height: 100,
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            boxShadow: AppShadows.infoCard,
          ),
          child: Stack(
            children: [
              At(59, 8, w: 57, h: 59, pin: .25, child: Image.asset(image)),
              At(0, 67,
                  w: 175,
                  grow: .5,
                  child: Text(label,
                      textAlign: TextAlign.center,
                      style: AppText.bold(16, selected ? AppColors.background : AppColors.text))),
            ],
          ),
        ),
      );

  Widget _kurirList(BuildContext context) => Container(
        width: context.fluid(362),
        height: 123,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(12),
          boxShadow: AppShadows.soft,
        ),
        child: Column(
          children: [
            for (final (i, (logo, nama)) in kurir.indexed)
              GestureDetector(
                onTap: () => onKurirChanged(i),
                child: Container(
                  height: 41,
                  padding: const EdgeInsets.only(left: 12),
                  decoration: BoxDecoration(
                    color: kurirDipilih == i ? AppColors.primarySoft : AppColors.background,
                    border: i == kurir.length - 1
                        ? null
                        : const Border(bottom: BorderSide(color: AppColors.filterLine)),
                  ),
                  child: Row(
                    children: [
                      Image.asset(logo, width: 38, height: 38, fit: BoxFit.contain),
                      const SizedBox(width: 8),
                      Text(nama, style: AppText.bold(16)),
                    ],
                  ),
                ),
              ),
          ],
        ),
      );
}
