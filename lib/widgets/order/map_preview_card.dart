import 'package:flutter/material.dart';

import '../../themes/app_colors.dart';
import '../../themes/app_shadows.dart';
import '../../utils/app_assets.dart';
import '../common/app_button.dart';
import '../common/at.dart';
import '../map/map_widgets.dart';
import '../../utils/extensions.dart';
import '../../models/pesanan.dart';
import '../map/peta_pesanan.dart';

/// Pratinjau peta rute 271px dengan tombol Lihat Detail.
class MapPreviewCard extends StatelessWidget {
  const MapPreviewCard({super.key, this.width = 362, this.pesanan, required this.onDetail});

  final double width;

  /// Bila ada, peta asli dengan titik toko dan penerima yang ditampilkan.
  final Pesanan? pesanan;
  final VoidCallback onDetail;

  @override
  Widget build(BuildContext context) => Container(
        width: context.fluid(width),
        height: 271,
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(24), boxShadow: AppShadows.infoCard),
        foregroundDecoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.primary),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            children: [
              Positioned.fill(
                child: pesanan != null
                    ? IgnorePointer(child: PetaPesanan(pesanan: pesanan!, interaktif: false))
                    : MapCanvas(
                  size: const Size(362, 271),
                  layers: const [
                    MapImage(offset: Offset(-268, -175), size: 868),
                    At(95, 51, child: RouteLine.pickup()),
                  ],
                  markers: [
                    (const Rect.fromLTWH(258, 14, 80, 104), Image.asset(AppAssets.markerMotor)),
                  ],
                ),
              ),
              At(210, 219, pin: 1, child: AppButton.small('Lihat Detail', width: 140, onTap: onDetail)),
            ],
          ),
        ),
      );
}
