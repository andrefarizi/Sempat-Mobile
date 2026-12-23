import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart' show LatLng;

import '../../themes/app_colors.dart';
import '../../themes/app_text_styles.dart';
import '../../utils/app_assets.dart';
import '../common/at.dart';
import '../common/sempat_icon.dart';
import '../../utils/extensions.dart';
import '../../models/pengguna.dart';
import '../../services/session_service.dart';
import 'peta_langsung.dart';

/// Peta statis. [offset] dan [size] mengikuti posisi gambar peta di Figma.
class MapImage extends StatelessWidget {
  const MapImage({super.key, this.asset = AppAssets.mapJalan, required this.offset, required this.size});

  final String asset;
  final Offset offset;
  final double size;

  @override
  Widget build(BuildContext context) =>
      At(offset.dx, offset.dy, w: size, h: size, child: Image.asset(asset, fit: BoxFit.fill));
}

/// Kotak peta kecil bergaris teal dengan pin lokasi (alamat).
class AddressMapBox extends StatelessWidget {
  const AddressMapBox({
    super.key,
    this.width = 362,
    this.height = 115,
    this.label = 'Pilih Lokasi',
    this.pinTop = 44,
    this.mapTop = -192,
    this.titik,
    this.onTap,
    this.footer,
  });

  final double width;
  final double height;
  final String label;
  final double pinTop;
  final double mapTop;

  /// Bila terhubung ke server, peta asli di titik ini yang ditampilkan.
  final Alamat? titik;
  final VoidCallback? onTap;
  final Widget? footer;

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          width: context.fluid(width),
          height: height,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
          foregroundDecoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.primary, width: 2),
          ),
          child: Stack(
            children: [
              if (titik != null && SessionService.api != null)
                // Ujung pin berada di pinTop + 40; titik peta digeser ke sana.
                Positioned(
                  left: 0,
                  right: 0,
                  top: pinTop + 40 - 200,
                  height: 400,
                  child: IgnorePointer(
                    child: PetaLangsung(
                      key: ValueKey((titik!.lat, titik!.lng)),
                      titik: [LatLng(titik!.lat, titik!.lng)],
                      interaktif: false,
                      attribution: const Alignment(1, -.25),
                    ),
                  ),
                )
              else
                MapImage(
                  asset: AppAssets.mapKota,
                  offset: Offset(-29, mapTop - context.extraWidth / 2),
                  size: context.fluid(420),
                ),
              Positioned(left: 0, right: 0, top: pinTop - 22, child: LocationPin(label: label)),
              ?footer,
            ],
          ),
        ),
      );
}

/// Label oranye + pin lokasi gradasi. Tinggi total 66.
class LocationPin extends StatelessWidget {
  const LocationPin({super.key, this.label = 'Pilih Lokasi'});

  final String label;

  @override
  Widget build(BuildContext context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          MapChip(label, height: 20, style: AppText.bold(12, AppColors.primaryLight)),
          Transform.translate(
            offset: const Offset(0, 2),
            child: const SempatIcon(
              AppIcons.location,
              size: 44,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [AppColors.primary, Color(0xFF0C6056)],
              ),
            ),
          ),
        ],
      );
}

/// Chip oranye di atas peta, contoh "Sedang Disiapkan".
class MapChip extends StatelessWidget {
  const MapChip(this.label, {super.key, this.width, this.height = 28, this.style});

  final String label;
  final double? width;
  final double height;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Container(
        width: width,
        height: height,
        padding: width == null ? const EdgeInsets.symmetric(horizontal: 10) : null,
        decoration: BoxDecoration(color: AppColors.secondary, borderRadius: BorderRadius.circular(12)),
        child: Center(
          widthFactor: width == null ? 1 : null,
          child: Text(label, maxLines: 1, softWrap: false, style: style ?? AppText.bold(16, AppColors.primaryLight)),
        ),
      );
}

/// Garis rute oranye di atas peta.
class RouteLine extends StatelessWidget {
  const RouteLine(this.points, {super.key, this.stroke = 8});

  /// Rute pembeli menuju toko penjual (206x267).
  const RouteLine.pickup({super.key})
      : points = const [Offset(9.5, 266.5), Offset(0, 220.5), Offset(79.5, 220.5), Offset(54, 56.5), Offset(193.5, 73), Offset(206, 0)],
        stroke = 8;

  /// Rute driver menuju pembeli (271x229).
  const RouteLine.driver({super.key})
      : points = const [Offset.zero, Offset(270.6, 24.8), Offset(261.7, 229)],
        stroke = 6;

  /// Rute driver pada header detail transaksi (289x245).
  const RouteLine.header({super.key})
      : points = const [Offset.zero, Offset(289, 26.5), Offset(279.5, 244.5)],
        stroke = 6;

  final List<Offset> points;
  final double stroke;

  @override
  Widget build(BuildContext context) => CustomPaint(painter: _RoutePainter(points, stroke));
}

class _RoutePainter extends CustomPainter {
  _RoutePainter(this.points, this.stroke);

  final List<Offset> points;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
      Path()..addPolygon(points, false),
      Paint()
        ..color = AppColors.secondary
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke,
    );
  }

  @override
  bool shouldRepaint(_RoutePainter old) => old.points != points || old.stroke != stroke;
}

/// Peta yang selalu memenuhi ruangnya. [layers] (gambar peta dan rute) memakai
/// koordinat Figma di bingkai [size] lalu diperbesar sampai penuh, sedangkan
/// [markers] ikut berpindah tetapi ukurannya tetap.
class MapCanvas extends StatelessWidget {
  const MapCanvas({super.key, required this.size, required this.layers, this.markers = const []});

  final Size size;
  final List<Widget> layers;
  final List<(Rect, Widget)> markers;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (_, box) {
          final scale = math.max(1.0, math.max(box.maxWidth / size.width, box.maxHeight / size.height));
          final left = (box.maxWidth - size.width * scale) / 2;
          return Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              Positioned(
                left: left,
                top: 0,
                width: size.width,
                height: size.height,
                child: Transform.scale(
                  scale: scale,
                  alignment: Alignment.topLeft,
                  // Koordinat peta tidak ikut melebar, jadi lebar layar dikunci ke Figma.
                  child: MediaQuery(
                    data: MediaQuery.of(context).copyWith(size: const Size(402, 874)),
                    child: Stack(clipBehavior: Clip.none, children: layers),
                  ),
                ),
              ),
              for (final (rect, child) in markers)
                Positioned.fromRect(
                  rect: Rect.fromCenter(
                    center: Offset(left + rect.center.dx * scale, rect.center.dy * scale),
                    width: rect.width,
                    height: rect.height,
                  ),
                  child: child,
                ),
            ],
          );
        },
      );
}
