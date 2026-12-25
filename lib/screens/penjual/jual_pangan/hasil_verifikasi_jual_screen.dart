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
import 'ubah_harga_popup.dart';
import '../../../models/dummy_data.dart';
import '../../../models/pangan.dart';
import '../../../widgets/popup/app_popup.dart';

/// Hasil verifikasi AI untuk pangan yang akan dijual.
class HasilVerifikasiJualScreen extends StatefulWidget {
  const HasilVerifikasiJualScreen({super.key, required this.photo, this.pangan = DummyData.rotiEnak});

  final String photo;

  /// Draf hasil verifikasi.
  final Pangan pangan;

  @override
  State<HasilVerifikasiJualScreen> createState() => _HasilVerifikasiJualScreenState();
}

class _HasilVerifikasiJualScreenState extends State<HasilVerifikasiJualScreen> {
  late int _harga = _pangan.rekomendasiHarga;

  Pangan get _pangan => widget.pangan;

  Future<void> _submit() async {
    if (!_pangan.layak) return context.resetTo(const PenjualMainScreen());
    final berhasil = await kirimAksi(
      context,
      loading: const LoadingPopup(title: 'Menyalurkan Pangan...'),
      wait: Duration.zero,
      aksi: (api) => api.terbitkanPangan(_pangan.id, harga: _harga),
    );
    if (!berhasil || !mounted) return;
    final periksa = await PenjualPopups.confirm(context, PenjualPopups.berhasilDisalurkan);
    if (mounted) await context.resetTo(PenjualMainScreen(initialIndex: periksa ? 1 : 0));
  }

  Future<void> _cancel() async {
    if (await PenjualPopups.confirm(context, PenjualPopups.batalPenjualan) && mounted) {
      unawaited(buangDraf(_pangan));
      await context.resetTo(const PenjualMainScreen());
    }
  }

  Future<void> _editHarga() async {
    final harga = await showUbahHargaPopup(context, rekomendasi: _pangan.rekomendasiHarga);
    if (harga != null && mounted) setState(() => _harga = harga);
  }

  @override
  Widget build(BuildContext context) => HasilVerifikasiLayout(
        photo: widget.photo,
        description:
            keteranganHasil(_pangan, 'AI telah menganalisis panganmu. Berikut perkiraan\nkondisi dan rekomendasinya'),
        buttonLabel: _pangan.layak ? 'Ayo Salurkan' : 'Kembali ke Beranda',
        onSubmit: _submit,
        onBack: _cancel,
        details: [
          ...infoRowWidgets([
            InfoRow('Nama Pangan', _pangan.nama),
            InfoRow('Berat', _pangan.beratLengkap),
            InfoRow('Masa Tahan', _pangan.masaTahan),
          ], top: 238, left: 11, right: 13),
          At(11, 372, child: Text('Rekomendasi Harga', style: AppText.book(14, AppColors.black))),
          Positioned(
            right: 13,
            top: 356,
            child: Text(_pangan.layak ? rupiah(_harga) : '-', style: AppText.bold(16, AppColors.black)),
          ),
          if (_pangan.layak) At(244, 385,
              pin: 1,
              child: GestureDetector(
                onTap: _editHarga,
                child: Container(
                  width: 104,
                  height: 23,
                  decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(30)),
                  child: Row(
                    children: [
                      const SizedBox(width: 9),
                      const SempatIcon(AppIcons.edit, size: 18, color: AppColors.primaryLight),
                      const SizedBox(width: 11),
                      Text('Edit Harga', style: AppText.bold(12, Colors.white)),
                    ],
                  ),
                ),
              )),
          ...infoRowWidgets([InfoRow('Kategori Pangan', _pangan.kategori), InfoRow.layak(_pangan.layak)],
              top: 426, left: 11, right: 13),
        ],
        recommendationHeight: tinggiRekomendasi(_pangan),
        recommendation: rekomendasiSpans(
          _pangan,
          ajakan: TextSpan(text: 'ditawarkan', style: AppText.bold(14, AppColors.primary)),
          penutup: ' kepada pembeli',
        ),
      );
}
