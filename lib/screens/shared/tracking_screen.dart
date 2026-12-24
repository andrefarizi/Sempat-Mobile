import 'package:flutter/material.dart';

import '../../themes/app_colors.dart';
import '../../themes/app_text_styles.dart';
import '../../utils/app_assets.dart';
import '../../utils/extensions.dart';
import '../../widgets/common/at.dart';
import '../../widgets/common/back_pill.dart';
import '../../widgets/common/sempat_page.dart';
import '../../widgets/map/map_widgets.dart';
import '../../widgets/order/contact_card.dart';
import '../../models/pesanan.dart';
import '../../widgets/map/peta_pesanan.dart';

enum TrackingView {
  /// Penjual melihat pembeli/driver menuju toko.
  menujuToko,

  /// Pembeli melihat driver menuju lokasinya.
  menujuPembeli,

  /// Pembeli melihat toko yang masih menyiapkan pesanan.
  disiapkan,
}

/// Peta posisi pembeli / driver beserta estimasi sampai.
class TrackingScreen extends StatelessWidget {
  const TrackingScreen({
    super.key,
    required this.view,
    required this.name,
    required this.avatar,
    this.onChat,
    this.onCall,
    this.pesanan,
  });

  static const _frame = Size(402, 874);

  final TrackingView view;
  final String name;
  final String avatar;
  final VoidCallback? onChat;
  final VoidCallback? onCall;

  /// Pesanan dari server. Posisi kurir tidak dilacak, jadi peta hanya memuat titik toko dan penerima.
  final Pesanan? pesanan;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Stack(
          children: [
            Positioned.fill(child: _map()),
            At(20, 60 + context.topShift, child: const BackPill()),
            Positioned(left: 0, right: 0, bottom: 0, child: _panel()),
          ],
        ),
      );

  Widget _map() => pesanan != null
      ? PetaPesanan(pesanan: pesanan!, padding: const EdgeInsets.fromLTRB(60, 150, 60, 200))
      : switch (view) {
        TrackingView.menujuToko => MapCanvas(
            size: _frame,
            layers: const [
              MapImage(offset: Offset(-233, 6), size: 868),
              At(130, 232, child: RouteLine.pickup()),
            ],
            markers: [
              (const Rect.fromLTWH(93, 467, 73, 76), Image.asset(AppAssets.markerToko)),
              (const Rect.fromLTWH(293, 195, 80, 104), Image.asset(AppAssets.markerMotor)),
            ],
          ),
        TrackingView.menujuPembeli => MapCanvas(
            size: _frame,
            layers: const [
              MapImage(offset: Offset(-129, 42), size: 813),
              At(90, 216, child: RouteLine.driver()),
            ],
            markers: [
              (const Rect.fromLTWH(16, 183, 93, 66), const MotorMarker(scale: .93)),
              (const Rect.fromLTWH(318, 434, 66, 74), Image.asset(AppAssets.avatarUser)),
            ],
          ),
        TrackingView.disiapkan => MapCanvas(
            size: _frame,
            layers: const [MapImage(offset: Offset(-104, 18), size: 786)],
            markers: [
              (const Rect.fromLTWH(117, 206, 148, 28), const MapChip('Sedang Disiapkan', width: 148)),
              (const Rect.fromLTWH(155, 234, 72, 74), Image.asset(AppAssets.markerToko)),
            ],
          ),
      };

  Widget _panel() {
    // Penjual: Pesan lalu Telp. Pembeli: Telp lalu Pesan.
    final chat = onChat == null ? null : ContactAction(icon: AppIcons.chat, label: 'Pesan', onTap: onChat!);
    final call = onCall == null ? null : ContactAction(icon: AppIcons.call, label: 'Telp', onTap: onCall!);
    final (first, last) = view == TrackingView.menujuToko ? (chat, call) : (call, chat);
    return BottomPanel(
      child: Stack(
        children: [
          At(34, 16, w: 53, h: 60, child: Image.asset(avatar)),
          At(87, 24, child: Text(
                  pesanan == null || pesanan!.status == StatusPesanan.dikirim
                      ? (pesanan?.antar ?? true ? 'Sedang dalam Perjalanan' : 'Siap Diambil')
                      : 'Sedang Disiapkan',
                  style: AppText.light(12, AppColors.black))),
          At(87, 42,
              w: 185,
              grow: 1,
              child: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.bold(18, AppColors.black))),
          if (first != null) At(281, 23, pin: 1, child: first),
          if (last != null) At(329, chat == null ? 20 : 23, pin: 1, child: last),
          At(41, 90, child: Text('Estimasi Sampai', style: AppText.light(12, AppColors.black))),
          Positioned(
            right: 37,
            top: 87,
            child: Text(pesanan == null ? '7 Menit' : !pesanan!.antar
                ? 'Ambil di Toko'
                : pesanan!.sisaWaktu ?? 'Menunggu Dikirim', style: AppText.bold(16, AppColors.secondary)),
          ),
        ],
      ),
    );
  }
}

/// Motor driver yang menghadap ke kanan di atas rute.
class MotorMarker extends StatelessWidget {
  const MotorMarker({super.key, this.scale = 1});

  final double scale;

  @override
  Widget build(BuildContext context) => OverflowBox(
        maxWidth: 120,
        maxHeight: 120,
        child: Transform.translate(
          offset: const Offset(-1, -2.8),
          child: Transform.rotate(
            angle: -96 * 3.14159 / 180,
            child: Image.asset(AppAssets.markerMotor, width: 80 * scale, height: 104 * scale),
          ),
        ),
      );
}
