import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../themes/app_colors.dart';
import '../../themes/app_shadows.dart';
import '../../themes/app_text_styles.dart';
import '../../utils/app_assets.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/at.dart';
import '../../widgets/common/notification_card.dart';
import '../../widgets/common/sempat_page.dart';
import '../../widgets/order/info_card.dart';
import '../../utils/extensions.dart';
import '../../models/pangan.dart';
import '../../services/api_client.dart';
import '../../services/session_service.dart';
import '../../widgets/common/foto.dart';

/// Kerangka halaman Hasil Verifikasi Pangan (jual dan donasi).
class HasilVerifikasiLayout extends StatelessWidget {
  const HasilVerifikasiLayout({
    super.key,
    required this.photo,
    required this.description,
    required this.details,
    required this.recommendation,
    this.recommendationHeight = 100,
    required this.buttonLabel,
    required this.onSubmit,
    required this.onBack,
  });

  final String photo;
  final String description;

  /// Baris di bawah foto, koordinat relatif terhadap kartu.
  final List<Widget> details;
  final List<InlineSpan> recommendation;
  final double recommendationHeight;
  final String buttonLabel;
  final VoidCallback onSubmit;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) => SempatPage(
        onBack: onBack,
        bottomSpace: 150,
        bottomBar: BottomPanel(
          child: Stack(
            children: [
              At(20, 19, w: 362, grow: 1, child: AppButton(buttonLabel, onTap: onSubmit)),
              At(20, 80,
                  w: 362,
                  grow: 1,
                  child: Text('Pastikan kembali kondisi pangan sebelum dijual atau\ndidonasikan',
                      textAlign: TextAlign.center, style: AppText.light(12, AppColors.black))),
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 0, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Hasil Verifikasi\nPangan', style: AppText.display(24, AppColors.primaryDark)),
              Text(description, style: AppText.book(14)),
              const SizedBox(height: 8),
              Text('Kondisi Pangan', style: AppText.bold(20, AppColors.black)),
              const SizedBox(height: 8),
              Transform.translate(
                offset: const Offset(-1, 0),
                child: SectionCard(
                  height: 507,
                  children: [
                    At(12, 18,
                        child: Container(
                          width: context.fluid(337),
                          height: 202,
                          clipBehavior: Clip.antiAlias,
                          decoration: BoxDecoration(borderRadius: BorderRadius.circular(12)),
                          foregroundDecoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.primary),
                          ),
                          child: Foto(photo,
                              alignment: photo.startsWith('assets/') ? const Alignment(0, .226) : Alignment.center),
                        )),
                    ...details,
                  ],
                ),
              ),
              const SizedBox(height: 17),
              Transform.translate(
                offset: const Offset(-1, 0),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: AppShadows.soft,
                  ),
                  child: NotificationCard(
                    image: AppAssets.notifDonasi,
                    title: 'Rekomendasi SEMPAT',
                    message: '',
                    messageSpans: recommendation,
                    height: recommendationHeight,
                    radius: 24,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
}

/// Kalimat rekomendasi: alasan server bila ada, selain itu kalimat dari desain.
List<InlineSpan> rekomendasiSpans(Pangan pangan, {required InlineSpan ajakan, required String penutup}) =>
    pangan.catatan.isNotEmpty
        ? [TextSpan(text: pangan.catatan)]
        : [const TextSpan(text: 'Kondisi pangan masih baik dan cocok '), ajakan, TextSpan(text: penutup)];

/// Kartu melebar ke bawah mengikuti panjang alasan dari server.
double tinggiRekomendasi(Pangan pangan) => 100 + 21.0 * math.max(0, (pangan.catatan.length / 32).ceil() - 2);

/// Penjelasan di atas hasil, jujur soal apakah foto benar-benar diperiksa AI.
String keteranganHasil(Pangan pangan, String contoh) => pangan.diperiksaAi
    ? contoh
    : 'Perkiraan dari kategori dan berat. Fotomu belum\ndiperiksa AI, jadi pastikan sendiri kondisinya';

/// Membatalkan draf yang tidak jadi disalurkan. Draf tidak pernah tampil ke pembeli,
/// jadi kegagalannya aman diabaikan.
Future<void> buangDraf(Pangan pangan) async {
  try {
    await SessionService.api?.batalkanPangan(pangan.id);
  } on ApiError {
    // Dibiarkan sebagai draf.
  }
}
