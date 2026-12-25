import 'package:flutter/material.dart';

import '../../../models/pangan.dart';
import '../../../themes/app_colors.dart';
import '../../../themes/app_text_styles.dart';
import '../../../utils/extensions.dart';
import '../../../widgets/common/app_button.dart';
import '../../../widgets/common/at.dart';
import '../../../widgets/popup/app_popup.dart';

/// Ringkasan harga sebelum pesanan dibuat. Mengembalikan true bila dilanjutkan.
class DetailPesananPopup extends StatelessWidget {
  const DetailPesananPopup({super.key, required this.pangan, required this.kurir, required this.ongkir});

  final Pangan pangan;

  /// null bila diambil sendiri.
  final String? kurir;
  final int ongkir;

  @override
  Widget build(BuildContext context) {
    final light = AppText.poppins(11, FontWeight.w300, AppColors.black);
    final regular = AppText.poppins(12, FontWeight.w400, AppColors.black);
    return PopupCard(
      height: 371,
      radius: 24,
      color: const Color(0xFFFFFAFA),
      children: [
        At(0, 17,
            w: 362,
            child: Text('Detail Pesanan Anda',
                textAlign: TextAlign.center, style: AppText.bold(20, AppColors.primary))),
        At(31, 73, child: Text('Rincian Pesanan', style: AppText.bold(18, AppColors.black))),
        At(31, 110, child: Text('${pangan.berat} ${pangan.nama}', style: light)),
        Positioned(right: 32, top: 110, child: Text(_titik(pangan.hargaAngka), style: regular)),
        if (kurir != null) ...[
          At(31, 152, child: Text('Estimasi Biaya antar', style: light)),
          At(31, 169, child: Text(kurir!, style: AppText.bold(14, AppColors.secondary))),
          At(31, 190, child: Text(pangan.id == 0 ? '2km' : '${pangan.jarak} km', style: light)),
          Positioned(right: 32, top: 152, child: Text(_titik(ongkir), style: regular)),
        ] else
          At(31, 152, child: Text('Ambil Sendiri', style: AppText.bold(14, AppColors.secondary))),
        const At(31, 221, w: 299, h: 1, child: ColoredBox(color: AppColors.primary)),
        At(31, 244, child: Text('Total Harga', style: AppText.bold(16, AppColors.black))),
        Positioned(
          right: 32,
          top: 244,
          child: Text(rupiah(pangan.hargaAngka + ongkir), style: AppText.bold(16, AppColors.black)),
        ),
        At(35, 309,
            child: AppButton.small('Batalkan',
                width: 141, style: AppButtonStyle.secondary, onTap: () => context.pop(false))),
        At(186, 309, child: AppButton.small('Lanjutkan', width: 141, onTap: () => context.pop(true))),
      ],
    );
  }

  static String _titik(int harga) => rupiah(harga).replaceFirst(' ', '.');
}
