import 'package:flutter/material.dart';

import '../../models/pengguna.dart';
import '../../themes/app_colors.dart';
import '../../themes/app_text_styles.dart';
import '../../utils/extensions.dart';
import '../../widgets/common/app_field.dart';
import '../../widgets/map/map_widgets.dart';
import '../shared/pilih_alamat_screen.dart';

/// Menyimpan titik peta dan detail lokasi yang diisi di [AlamatFields].
class AlamatController {
  final titik = ValueNotifier<Alamat?>(null);
  final detail = TextEditingController();

  /// Alamat lengkap, atau null bila titiknya belum dipilih.
  Alamat? get hasil => titik.value?.denganDetail(detail.text.trim());

  void dispose() {
    titik.dispose();
    detail.dispose();
  }
}

/// Judul alamat, peta, dan isian detail lokasi (dipakai penjual dan pembeli).
class AlamatFields extends StatelessWidget {
  const AlamatFields({super.key, required this.title, required this.controller});

  final String title;
  final AlamatController controller;

  Future<void> _pilih(BuildContext context) async {
    final alamat = await context.push<Alamat>(PilihAlamatScreen(awal: controller.titik.value));
    if (alamat != null) controller.titik.value = alamat;
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
        valueListenable: controller.titik,
        builder: (_, titik, _) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: AppText.bold(16, AppColors.black)),
            const SizedBox(height: 7),
            Text('Cari Alamat di Map', style: AppText.book(14, AppColors.black)),
            const SizedBox(height: 6),
            AddressMapBox(
              titik: titik,
              label: titik == null ? 'Pilih Lokasi' : 'Lokasi Dipilih',
              onTap: () => _pilih(context),
            ),
            if (titik != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(titik.alamat,
                    maxLines: 2, overflow: TextOverflow.ellipsis, style: AppText.light(12, AppColors.primaryDark)),
              ),
            const SizedBox(height: 7),
            Text('Detail Lokasi', style: AppText.book(14, AppColors.black)),
            AppField(
              controller: controller.detail,
              hint: 'Masukkan Detail Lokasi',
              height: 101,
              multiline: true,
              maxLength: 300,
            ),
          ],
        ),
      );
}
