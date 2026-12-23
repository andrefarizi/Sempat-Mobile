import 'package:flutter/material.dart';

import '../../themes/app_colors.dart';
import '../../themes/app_shadows.dart';
import '../../themes/app_text_styles.dart';

enum AppButtonStyle { primary, secondary, danger }

/// Tombol pil SEMPAT. Tinggi 54 untuk aksi utama, 40 untuk aksi di kartu/pop up.
class AppButton extends StatelessWidget {
  const AppButton(
    this.label, {
    super.key,
    required this.onTap,
    this.style = AppButtonStyle.primary,
    this.width = double.infinity,
    this.height = 54,
  });

  /// Varian kecil (tinggi 40, tanpa bayangan).
  const AppButton.small(
    this.label, {
    super.key,
    required this.onTap,
    this.style = AppButtonStyle.primary,
    this.width = 144,
  }) : height = 40;

  final String label;
  final VoidCallback? onTap;
  final AppButtonStyle style;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final secondary = style == AppButtonStyle.secondary;
    final fill = switch (style) {
      AppButtonStyle.primary => AppColors.primary,
      AppButtonStyle.secondary => AppColors.primaryLight,
      AppButtonStyle.danger => AppColors.danger,
    };
    final radius = BorderRadius.circular(24);

    return Opacity(
      opacity: onTap == null ? .5 : 1,
      child: DecoratedBox(
        decoration: BoxDecoration(borderRadius: radius, boxShadow: height > 40 ? AppShadows.button : null),
        child: Material(
          color: fill,
          borderRadius: radius,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Container(
              width: width,
              height: height,
              alignment: Alignment.center,
              decoration: secondary
                  ? BoxDecoration(borderRadius: radius, border: Border.all(color: AppColors.primaryDark))
                  : null,
              child: Text(
                label,
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.visible,
                style: AppText.bold(16, secondary ? AppColors.primaryDark : Colors.white),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
