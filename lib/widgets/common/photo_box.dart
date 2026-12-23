import 'package:flutter/material.dart';

import '../../themes/app_colors.dart';
import '../../themes/app_shadows.dart';
import '../../themes/app_text_styles.dart';
import '../../utils/app_assets.dart';
import 'app_button.dart';
import 'at.dart';
import 'sempat_icon.dart';
import '../../utils/extensions.dart';
import 'foto.dart';

/// Kotak ambil foto. Setelah terisi menampilkan foto dan tombol Ambil Ulang.
class PhotoBox extends StatelessWidget {
  const PhotoBox({
    super.key,
    required this.label,
    required this.photo,
    required this.onTap,
    this.width = 362,
    this.dim = false,
    this.buttonOffset = const Offset(197, 184),
    this.alignment = const Alignment(0, .305),
  });

  final String label;
  final String? photo;
  final VoidCallback onTap;
  final double width;
  final bool dim;
  final Offset buttonOffset;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: photo == null ? onTap : null,
        child: Container(
          width: context.fluid(width),
          height: 235,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(24),
            boxShadow: AppShadows.soft,
          ),
          foregroundDecoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.primary),
          ),
          child: Stack(
            children: [
              if (photo == null) ...[
                At(152, 72,
                    pin: .5,
                    child: Container(
                      width: 57,
                      height: 56,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                      child: const SempatIcon(AppIcons.camera, size: 37, color: AppColors.background),
                    )),
                At(0, 136,
                    w: width, grow: 1, child: Text(label, textAlign: TextAlign.center, style: AppText.bold(18))),
              ] else ...[
                Positioned.fill(child: Foto(photo!, alignment: photo!.startsWith('assets/') ? alignment : Alignment.center)),
                if (dim) Positioned.fill(child: ColoredBox(color: Colors.black.withValues(alpha: .5))),
                At(buttonOffset.dx, buttonOffset.dy,
                    pin: 1,
                    child: AppButton.small('Ambil Ulang', width: 140, onTap: onTap)),
              ],
            ],
          ),
        ),
      );
}
