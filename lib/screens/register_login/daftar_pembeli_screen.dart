import 'package:flutter/material.dart';

import '../../models/user_role.dart';
import '../../themes/app_colors.dart';
import '../../themes/app_text_styles.dart';
import '../../utils/extensions.dart';
import '../../widgets/common/sempat_page.dart';
import 'daftar_footer.dart';
import 'daftar_header.dart';
import '../../services/sempat_api.dart';
import '../../widgets/common/data_view.dart';
import 'alamat_fields.dart';

/// Pendaftaran pembeli tahap 2: alamat pembeli.
class DaftarPembeliScreen extends StatefulWidget {
  const DaftarPembeliScreen({super.key, this.akun = const {}});

  /// Isian tahap 1.
  final Json akun;

  @override
  State<DaftarPembeliScreen> createState() => _DaftarPembeliScreenState();
}

class _DaftarPembeliScreenState extends State<DaftarPembeliScreen> {
  final _alamat = AlamatController();

  @override
  void dispose() {
    _alamat.dispose();
    super.dispose();
  }

  Json? _data() {
    final alamat = _alamat.hasil;
    if (alamat == null) {
      beriPesan(context, 'Pilih alamatmu di peta dulu');
      return null;
    }
    return {...widget.akun, 'alamat': alamat.toJson()};
  }

  @override
  Widget build(BuildContext context) => SempatPage(
        title: 'Daftar Pembeli',
        headerHeight: 170,
        headerChildren: daftarHeaderChildren(step: 2, onPreviousStep: context.pop),
        bottomSpace: 160,
        bottomBar: DaftarFooter(label: 'Buat Akun', role: UserRole.pembeli, data: _data),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Di Mana Kamu\nBerada?', style: AppText.display(24)),
              Text('Kami gunakan lokasimu untuk menemukan\npangan terdekat.',
                  style: AppText.bold(16, AppColors.textMuted)),
              const SizedBox(height: 24),
              AlamatFields(title: 'Alamat Pembeli', controller: _alamat),
            ],
          ),
        ),
      );
}
