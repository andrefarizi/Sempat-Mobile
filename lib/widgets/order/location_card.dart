import 'package:flutter/material.dart';

import '../../models/dummy_data.dart';
import '../../themes/app_colors.dart';
import '../../themes/app_shadows.dart';
import '../../themes/app_text_styles.dart';
import '../../utils/app_assets.dart';
import '../common/at.dart';
import '../../utils/extensions.dart';
import '../../services/session_service.dart';

/// Kartu "Lokasi Saya" dengan pin rumah.
class LocationCard extends StatelessWidget {
  const LocationCard({
    super.key,
    this.width = 360,
    this.height = 91,
    this.pinOffset = const Offset(23, 25),
    this.textTop = 30,
    this.address,
    this.leading,
    this.trailing,
    this.onTap,
  });

  final double width;
  final double height;
  final Offset pinOffset;
  final double textTop;

  /// Null: alamat utama akun yang sedang masuk.
  final String? address;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          width: context.fluid(width),
          height: height,
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(12),
            boxShadow: AppShadows.location,
          ),
          foregroundDecoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.primary),
          ),
          child: Stack(
            children: [
              ?leading,
              At(pinOffset.dx, pinOffset.dy,
                  w: 25, h: 43, child: Image.asset(AppAssets.pinLokasi, fit: BoxFit.contain)),
              At(pinOffset.dx + 41, textTop, child: Text('Lokasi Saya', style: AppText.bold(12, AppColors.black))),
              At(pinOffset.dx + 41, textTop + 18,
                  w: 226, grow: 1, child: Text(address ?? SessionService.pengguna?.alamat?.lengkap ?? DummyData.alamatPembeli, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppText.light(11, AppColors.black))),
              ?trailing,
            ],
          ),
        ),
      );
}
