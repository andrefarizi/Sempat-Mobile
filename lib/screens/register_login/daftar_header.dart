import 'package:flutter/material.dart';

import '../../themes/app_colors.dart';
import '../../themes/app_text_styles.dart';
import '../../utils/app_assets.dart';
import '../../widgets/common/at.dart';
import '../../widgets/common/sempat_icon.dart';

/// Batang progres dan chip "Tahap n" pada header pendaftaran.
List<Widget> daftarHeaderChildren({required int step, VoidCallback? onPreviousStep}) => [
      At(20, 114, w: 175, grow: .5, child: _bar(true)),
      At(207, 114, w: 175, pin: .5, grow: .5, child: _bar(step > 1)),
      if (step > 1)
        At(19, 142,
            child: GestureDetector(
              onTap: onPreviousStep,
              child: Container(
                width: 26,
                height: 22,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: AppColors.secondarySoft, borderRadius: BorderRadius.circular(12)),
                child: Transform.flip(
                  flipX: true,
                  child: const SempatIcon(AppIcons.chevron, size: 18, color: AppColors.secondary),
                ),
              ),
            )),
      At(step > 1 ? 54 : 20, 142,
          child: Container(
            width: 96,
            height: 22,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: AppColors.secondary, borderRadius: BorderRadius.circular(12)),
            child: Text('Tahap $step', style: AppText.bold(14, AppColors.sheet)),
          )),
    ];

Widget _bar(bool active) => Container(
      height: 4,
      decoration: BoxDecoration(
        color: active ? AppColors.primary : AppColors.searchField,
        borderRadius: BorderRadius.circular(12),
      ),
    );
