import 'package:flutter/material.dart';

import '../../themes/app_colors.dart';
import '../../themes/app_text_styles.dart';
import '../../utils/extensions.dart';
import '../../widgets/common/sempat_page.dart';
import '../../widgets/popup/loading_ring.dart';
import 'donasi_pangan/hasil_verifikasi_donasi_screen.dart';
import 'jual_pangan/hasil_verifikasi_jual_screen.dart';
import '../../models/dummy_data.dart';
import '../../models/kategori_pangan.dart';
import '../../services/api_client.dart';
import '../../services/session_service.dart';
import '../../widgets/common/data_view.dart';

/// Loading saat AI memeriksa foto pangan, lalu membuka hasil verifikasi.
class VerifikasiLoadingScreen extends StatefulWidget {
  const VerifikasiLoadingScreen({
    super.key,
    required this.donasi,
    required this.photo,
    this.nama = '',
    this.beratGram = 0,
    this.kategori = KategoriPangan.lainnya,
  });

  final bool donasi;
  final String photo;
  final String nama;
  final int beratGram;
  final KategoriPangan kategori;

  @override
  State<VerifikasiLoadingScreen> createState() => _VerifikasiLoadingScreenState();
}

class _VerifikasiLoadingScreenState extends State<VerifikasiLoadingScreen> {
  @override
  void initState() {
    super.initState();
    _periksa();
  }

  Future<void> _periksa() async {
    final api = SessionService.api;
    var pangan = DummyData.rotiEnak;
    if (api == null) {
      await Future<void>.delayed(const Duration(milliseconds: 2200));
    } else {
      try {
        pangan = await api.verifikasiPangan(
          donasi: widget.donasi,
          nama: widget.nama,
          kategori: widget.kategori,
          beratGram: widget.beratGram,
          berkasFoto: widget.photo,
        );
      } on ApiError catch (e) {
        if (!mounted) return;
        beriPesan(context, e.pesan);
        context.pop();
        return;
      }
    }
    if (!mounted) return;
    await context.replaceWith(widget.donasi
        ? HasilVerifikasiDonasiScreen(photo: widget.photo, pangan: pangan)
        : HasilVerifikasiJualScreen(photo: widget.photo, pangan: pangan));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Stack(
          children: [
            const Positioned(left: 0, right: 0, top: 0, child: StatusStrip()),
            Positioned(
              left: 0,
              right: 0,
              top: (MediaQuery.sizeOf(context).height - 874) / 2 + 321,
              child: Column(
                children: [
                  const LoadingRing(),
                  const SizedBox(height: 21),
                  Text(SessionService.api == null ? 'AI Sedang Memeriksa Panganmu' : 'Sedang Memeriksa Panganmu',
                      style: AppText.bold(16, AppColors.primaryDark)),
                  const SizedBox(height: 4),
                  Text('Menganalisis kondisi dan kelayakan pangan...', style: AppText.light(12, AppColors.black)),
                ],
              ),
            ),
          ],
        ),
      );
}
