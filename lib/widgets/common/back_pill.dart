import 'package:flutter/material.dart';

import '../../themes/app_colors.dart';
import '../../utils/app_assets.dart';
import '../../utils/extensions.dart';
import 'sempat_icon.dart';

/// Tombol panah 62x40 di header. [forward] membalik arah panah ke kanan.
class BackPill extends StatelessWidget {
  const BackPill({super.key, this.onTap, this.forward = false});

  final VoidCallback? onTap;
  final bool forward;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: forward ? 'Selanjutnya' : 'Kembali',
        child: Material(
          color: AppColors.primaryLight,
          borderRadius: BorderRadius.circular(24),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap ?? () => Navigator.of(context).canPop() ? context.pop() : null,
            child: SizedBox(
              width: 62,
              height: 40,
              child: Center(
                child: Transform.flip(
                  flipX: !forward,
                  child: const SempatIcon(AppIcons.chevron, size: 30, color: AppColors.primaryDark),
                ),
              ),
            ),
          ),
        ),
      );
}
