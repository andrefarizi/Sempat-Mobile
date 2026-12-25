import 'package:flutter/material.dart';

import '../../themes/app_colors.dart';
import '../../themes/app_text_styles.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/at.dart';
import '../../widgets/order/info_card.dart';
import '../../widgets/order/status_stepper.dart';

/// Kartu status dengan stepper, pesan, dan tombol Perbarui Status.
class SellerStatusCard extends StatelessWidget {
  const SellerStatusCard({
    super.key,
    required this.width,
    required this.step,
    required this.delivery,
    required this.message,
    this.title,
    this.onUpdate,
    this.height = 220,
  });

  final double width;
  final double height;
  final int step;
  final bool delivery;

  /// Judul tebal saat proses sudah tidak bisa diperbarui.
  final String? title;
  final String message;
  final VoidCallback? onUpdate;

  @override
  Widget build(BuildContext context) => SectionCard(
        width: width,
        height: height,
        children: [
          At(0, 0, w: width, grow: 1, child: StatusStepper(step: step, delivery: delivery)),
          if (title != null)
            At(0, 117,
                w: width,
                grow: 1,
                child: Text(title!, textAlign: TextAlign.center, style: AppText.bold(18, AppColors.black))),
          At(0, title == null ? 110 : 148,
              w: width,
                grow: 1,
              child: Text(message, textAlign: TextAlign.center, style: AppText.book(14, AppColors.black))),
          if (onUpdate != null)
            At(width / 2 - 70 + (width == 366 ? 0 : 1.5), 147,
                pin: .5,
                child: AppButton.small('Perbarui Status', width: 150, onTap: onUpdate)),
        ],
      );
}

/// Kartu kosong "Belum ada Pembeli / Penerima" (tinggi 145).
class EmptyContactCard extends StatelessWidget {
  const EmptyContactCard({
    super.key,
    required this.title,
    required this.message,
    required this.buttonLabel,
    required this.onTap,
  });

  final String title;
  final String message;
  final String buttonLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => SectionCard(
        height: 145,
        children: [
          At(0, 17, w: 362, grow: 1, child: Text(title, textAlign: TextAlign.center, style: AppText.bold(20))),
          At(0, 47,
              w: 362,
              grow: 1,
              child: Text(message, textAlign: TextAlign.center, style: AppText.light(12, AppColors.black))),
          At(114, 89,
              pin: .5,
              child: AppButton.small(buttonLabel, width: 134, style: AppButtonStyle.secondary, onTap: onTap)),
        ],
      );
}
