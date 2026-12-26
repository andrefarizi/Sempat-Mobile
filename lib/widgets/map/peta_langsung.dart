import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../themes/app_colors.dart';
import '../../themes/app_text_styles.dart';

/// Pusat Kota Medan, dipakai sebelum pengguna memilih lokasi.
const pusatMedan = LatLng(3.5952, 98.6722);

/// Kamera yang memperlihatkan semua [titik].
CameraFit muatSemua(List<LatLng> titik, EdgeInsets padding) =>
    CameraFit.bounds(bounds: LatLngBounds.fromPoints(titik), padding: padding, maxZoom: 17);

/// Peta OpenStreetMap. Dengan dua [titik] atau lebih, peta menyesuaikan zoom agar semuanya terlihat.
class PetaLangsung extends StatelessWidget {
  const PetaLangsung({
    super.key,
    this.controller,
    required this.titik,
    this.penanda = const [],
    this.rute,
    this.interaktif = true,
    this.onBerhenti,
    this.padding = const EdgeInsets.all(60),
    this.attribution = Alignment.bottomRight,
  });

  final MapController? controller;
  final List<LatLng> titik;

  /// Penanda untuk tiap [titik]; boleh kosong.
  final List<Widget> penanda;

  /// Rute lewat jalan. Selama null, [titik] dihubungkan garis lurus putus-putus.
  final List<LatLng>? rute;
  final bool interaktif;

  /// Dipanggil dengan titik tengah setelah peta selesai digeser.
  final ValueChanged<LatLng>? onBerhenti;
  final EdgeInsets padding;
  final Alignment attribution;

  @override
  Widget build(BuildContext context) => FlutterMap(
        mapController: controller,
        options: MapOptions(
          initialCenter: titik.first,
          initialZoom: 16,
          minZoom: 4,
          maxZoom: 19,
          initialCameraFit: titik.toSet().length < 2
              ? null
              : muatSemua(titik, padding),
          interactionOptions: InteractionOptions(
            flags: interaktif ? InteractiveFlag.all & ~InteractiveFlag.rotate : InteractiveFlag.none,
          ),
          onMapEvent: (e) {
            if (e is MapEventMoveEnd || e is MapEventFlingAnimationEnd || e is MapEventDoubleTapZoomEnd) {
              onBerhenti?.call(e.camera.center);
            }
          },
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'com.example.sempat',
            maxNativeZoom: 19,
          ),
          if (titik.length > 1)
            PolylineLayer(polylines: [
              Polyline(
                points: rute ?? titik,
                color: AppColors.secondary,
                strokeWidth: 5,
                pattern: rute == null ? StrokePattern.dashed(segments: const [14, 9]) : const StrokePattern.solid(),
              ),
            ]),
          if (penanda.isNotEmpty)
            MarkerLayer(markers: [
              for (final (i, child) in penanda.indexed)
                Marker(point: titik[i], width: 66, height: 70, alignment: Alignment.topCenter, child: child),
            ]),
          Align(
            alignment: attribution,
            child: ColoredBox(
              color: Colors.white70,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text('© OpenStreetMap', style: AppText.light(9, AppColors.black)),
              ),
            ),
          ),
        ],
      );
}
