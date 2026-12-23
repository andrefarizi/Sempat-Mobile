import 'package:flutter/material.dart';

import '../../themes/app_colors.dart';
import '../../themes/app_shadows.dart';
import '../../utils/app_assets.dart';
import 'sempat_icon.dart';

/// Tombol lonceng bulat 44x44.
class NotificationButton extends StatelessWidget {
  const NotificationButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: 'Notifikasi',
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.background,
              shape: BoxShape.circle,
              boxShadow: AppShadows.floating,
            ),
            child: const SempatIcon(AppIcons.bell, color: AppColors.primary),
          ),
        ),
      );
}
