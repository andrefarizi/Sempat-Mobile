import 'dart:async';

import 'package:flutter/material.dart';

import '../../../themes/app_colors.dart';
import '../../../themes/app_text_styles.dart';
import '../../../utils/app_assets.dart';
import '../../../utils/extensions.dart';
import '../../../widgets/common/at.dart';
import '../../../widgets/common/sempat_icon.dart';
import '../../../widgets/order/info_card.dart';
import '../hasil_verifikasi_widgets.dart';
import '../penjual_main_screen.dart';
import '../penjual_popups.dart';
import 'pilih_penerima_screen.dart';
import '../../../models/dummy_data.dart';
import '../../../models/pangan.dart';
import '../../../widgets/popup/app_popup.dart';

/// Hasil verifikasi AI untuk pangan yang akan didonasikan.
class HasilVerifikasiDonasiScreen extends StatelessWidget {
  const HasilVerifikasiDonasiScreen({super.key, required this.photo, this.pangan = DummyData.rotiEnak});

  final String photo;

  /// Draf hasil verifikasi.
  final Pangan pangan;

  Future<void> _submit(BuildContext context) async {
    if (!pangan.layak) return context.resetTo(const PenjualMainScreen());
    final berhasil = await kirimAksi(
      context,
      loading: const LoadingPopup(title: 'Menyalurkan Pangan...'),
      wait: Duration.zero,
      aksi: (api) => api.terbitkanPangan(pangan.id),
    );
    if (!berhasil || !context.mounted) return;
    final pilih = await PenjualPopups.confirm(context, PenjualPopups.berhasilDidonasikan);
    if (!context.mounted) return;
    if (pilih) {
      await context.replaceWith(PilihPenerimaScreen(pangan: pangan));
    } else {
      await context.resetTo(const PenjualMainScreen());
    }
  }

  Future<void> _cancel(BuildContext context) async {
    if (await PenjualPopups.confirm(context, PenjualPopups.batalDonasiForm) && context.mounted) {
      unawaited(buangDraf(pangan));
      await context.resetTo(const PenjualMainScreen());
    }
  }

  @override
  Widget build(BuildContext context) => HasilVerifikasiLayout(
        photo: photo,
        description: keteranganHasil(pangan, 'AI telah menganalisis panganmu dan memberikan\nrekomendasi donasi'),
        buttonLabel: pangan.layak ? 'Ayo Donasikan' : 'Kembali ke Beranda',
        onSubmit: () => _submit(context),
        onBack: () => _cancel(context),
        details: [
          ...infoRowWidgets([
            InfoRow('Nama Pangan', pangan.nama),
            InfoRow('Kategori Pangan', pangan.kategori),
            InfoRow('Berat', pangan.beratLengkap, gap: 38),
            InfoRow.layak(pangan.layak),
            InfoRow('Masa Tahan', pangan.masaTahan),
          ], top: 238, left: 11, right: 13),
          if (pangan.layak) At(11, 454,
              child: Container(
                width: 212,
                height: 31,
                decoration: BoxDecoration(color: AppColors.secondary, borderRadius: BorderRadius.circular(6)),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SempatIcon(AppIcons.like, color: AppColors.primaryLight),
                    Text('LAYAK DIDONASIKAN', style: AppText.bold(14, AppColors.primaryLight)),
                  ],
                ),
              )),
        ],
        recommendationHeight: tinggiRekomendasi(pangan),
        recommendation: rekomendasiSpans(
          pangan,
          ajakan: TextSpan(text: 'didonasikan', style: AppText.book(14, AppColors.primary)),
          penutup: ' ke yang membutuhkan',
        ),
      );
}
