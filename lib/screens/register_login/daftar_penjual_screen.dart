import 'package:flutter/material.dart';

import '../../models/user_role.dart';
import '../../themes/app_colors.dart';
import '../../themes/app_text_styles.dart';
import '../../utils/extensions.dart';
import '../../widgets/common/app_dropdown.dart';
import '../../widgets/common/app_field.dart';
import '../../widgets/common/sempat_page.dart';
import 'daftar_footer.dart';
import 'daftar_header.dart';
import '../../services/sempat_api.dart';
import '../../utils/validasi.dart';
import '../../widgets/common/data_view.dart';
import 'alamat_fields.dart';

/// Pendaftaran penjual tahap 2: data usaha dan alamat outlet.
class DaftarPenjualScreen extends StatefulWidget {
  const DaftarPenjualScreen({super.key, this.akun = const {}});

  /// Isian tahap 1.
  final Json akun;

  static const kategori = ['Pedagang Pangan', 'UMKM Kuliner', 'Katering', 'Lainnya'];

  @override
  State<DaftarPenjualScreen> createState() => _DaftarPenjualScreenState();
}

class _DaftarPenjualScreenState extends State<DaftarPenjualScreen> {
  String _kategori = DaftarPenjualScreen.kategori.first;
  final _usaha = TextEditingController();
  final _alamat = AlamatController();

  @override
  void dispose() {
    _usaha.dispose();
    _alamat.dispose();
    super.dispose();
  }

  Json? _data() {
    final alamat = _alamat.hasil;
    final salah = Validasi.wajib(_usaha.text, 'Nama usaha') ?? (alamat == null ? 'Pilih alamat outletmu di peta dulu' : null);
    if (salah != null) {
      beriPesan(context, salah);
      return null;
    }
    return {
      ...widget.akun,
      'namaUsaha': _usaha.text.trim(),
      'kategoriUsaha': _kategori,
      'alamat': alamat!.toJson(),
    };
  }

  @override
  Widget build(BuildContext context) => SempatPage(
        title: 'Daftar Penjual',
        headerHeight: 170,
        headerChildren: daftarHeaderChildren(step: 2, onPreviousStep: context.pop),
        bottomSpace: 160,
        bottomBar: DaftarFooter(label: 'Mulai Berjualan', role: UserRole.penjual, data: _data),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Ceritakan Tentang\nUsahamu', style: AppText.display(24)),
              Text('Lengkapi informasi agar panganmu mudah\nditemukan', style: AppText.bold(16, AppColors.textMuted)),
              const SizedBox(height: 24),
              LabeledField(
                  label: 'Nama Usaha', field: AppField(controller: _usaha, hint: 'Masukkan Nama Perusahaan', maxLength: 80)),
              const SizedBox(height: 16),
              LabeledField(
                label: 'Kategori Penjual',
                field: AppDropdown(
                  options: DaftarPenjualScreen.kategori,
                  value: _kategori,
                  onChanged: (v) => setState(() => _kategori = v),
                ),
              ),
              const SizedBox(height: 16),
              AlamatFields(title: 'Alamat Outlet Penjual', controller: _alamat),
            ],
          ),
        ),
      );
}
