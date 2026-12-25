import 'package:flutter/material.dart';

import '../../themes/app_colors.dart';
import '../../themes/app_shadows.dart';
import '../../themes/app_text_styles.dart';
import '../../utils/app_assets.dart';
import '../../utils/extensions.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/app_field.dart';
import '../../widgets/common/at.dart';
import '../../widgets/common/photo_box.dart';
import '../../widgets/common/sempat_icon.dart';
import '../../widgets/common/sempat_page.dart';
import '../../widgets/food/category_list.dart';
import '../shared/camera_screen.dart';
import 'penjual_popups.dart';
import 'verifikasi_loading_screen.dart';
import '../../models/kategori_pangan.dart';
import '../../utils/validasi.dart';
import '../../widgets/common/data_view.dart';

/// Form foto dan data pangan, dipakai alur Jual Pangan dan Donasi Pangan.
class FormPanganScreen extends StatefulWidget {
  const FormPanganScreen({super.key, required this.donasi, this.initialPhoto});

  final bool donasi;
  final String? initialPhoto;

  @override
  State<FormPanganScreen> createState() => _FormPanganScreenState();
}

class _FormPanganScreenState extends State<FormPanganScreen> {
  static const _units = ['Kg', 'g'];

  late String? _photo = widget.initialPhoto;
  int _unit = 0;
  int? _kategori;
  final _nama = TextEditingController();
  final _berat = TextEditingController();

  @override
  void dispose() {
    _nama.dispose();
    _berat.dispose();
    super.dispose();
  }

  Future<void> _verifikasi() async {
    final gram = Validasi.gram(_berat.text, kilogram: _unit == 0);
    final salah = Validasi.wajib(_nama.text, 'Nama pangan') ??
        (gram == null ? 'Isi berat pangan dengan angka, paling banyak 1.000 kg' : null) ??
        (_kategori == null ? 'Pilih kategori pangan' : null);
    if (salah != null) return beriPesan(context, salah);
    await context.push<void>(VerifikasiLoadingScreen(
      donasi: widget.donasi,
      photo: _photo!,
      nama: _nama.text.trim(),
      beratGram: gram!,
      kategori: KategoriPangan.values[_kategori!],
    ));
  }

  Future<void> _takePhoto() async {
    final photo = await ambilFoto(context, scene: AppAssets.pangan('roti_enak'));
    if (photo != null && mounted) setState(() => _photo = photo);
  }

  Future<void> _cancel() async {
    final popup = widget.donasi ? PenjualPopups.batalDonasiForm : PenjualPopups.batalPenjualan;
    if (await PenjualPopups.confirm(context, popup) && mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) => SempatPage(
        title: widget.donasi ? 'Donasi Pangan' : 'Jual Pangan',
        onBack: _cancel,
        bottomSpace: 27,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 27),
            _title('Foto Panganmu'),
            Padding(
              padding: const EdgeInsets.only(left: 20),
              child: Text('Foto pangan dengan jelas SEMPAT akan\nmembantu  mengenali kondisinya',
                  style: AppText.book(14)),
            ),
            const SizedBox(height: 3),
            Padding(
              padding: const EdgeInsets.only(left: 20),
              child: PhotoBox(label: 'Ambil Foto Pangan', photo: _photo, onTap: _takePhoto, dim: true),
            ),
            const SizedBox(height: 20),
            _title('Nama Pangan'),
            Padding(
              padding: const EdgeInsets.only(left: 20),
              child: AppField(controller: _nama, width: 361, hint: 'contoh : Tomat Segar', maxLength: 60),
            ),
            const SizedBox(height: 13),
            _title('Berat Pangan'),
            Padding(
              padding: const EdgeInsets.only(left: 20),
              child: SizedBox(
                width: context.fluid(361),
                height: 60,
                child: Stack(
                  children: [
                    AppField(
                        controller: _berat,
                        width: 361,
                        hint: 'contoh : 250g',
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        maxLength: 8),
                    At(225, 11,
                        pin: 1,
                        child: UnitSelector(
                          label: _units[_unit],
                          onPrevious: _unit == 0 ? null : () => setState(() => _unit--),
                          onNext: _unit == _units.length - 1 ? null : () => setState(() => _unit++),
                        )),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 13),
            _title('Kategori Pangan'),
            const SizedBox(height: 13),
            CategoryList(selected: _kategori, onSelected: (i) => setState(() => _kategori = i)),
            if (_photo == null) ...[
              const SizedBox(height: 51),
              Center(
                child: Container(
                  width: context.fluid(360),
                  height: 28,
                  alignment: Alignment.center,
                  decoration:
                      BoxDecoration(color: AppColors.primarySoft, borderRadius: BorderRadius.circular(12)),
                  child: Text('Lengkapi data pangan untuk melanjutkan',
                      style: AppText.light(12, AppColors.primaryDark)),
                ),
              ),
              const SizedBox(height: 28),
            ] else ...[
              SizedBox(height: widget.donasi ? 29 : 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: AppButton(
                  'Mulai Verifikasi',
                  onTap: _verifikasi,
                ),
              ),
              const SizedBox(height: 7),
              SizedBox(
                width: double.infinity,
                child: Text(
                  'SEMPAT dapat melakukan kesalahan. Pastikan hasil verifikasi\n'
                  'sesuai dengan kondisi pangan sebenarnya',
                  textAlign: TextAlign.center,
                  style: AppText.light(12, AppColors.black),
                ),
              ),
            ],
          ],
        ),
      );

  Widget _title(String text) => Padding(
        padding: const EdgeInsets.only(left: 20),
        child: Text(text, style: AppText.bold(18, AppColors.primaryDark)),
      );
}

/// Pemilih satuan berat dengan panah kiri dan kanan (125x38).
class UnitSelector extends StatelessWidget {
  const UnitSelector({super.key, required this.label, this.onPrevious, this.onNext});

  final String label;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) => Container(
        width: 125,
        height: 38,
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.primaryDark),
          boxShadow: AppShadows.soft,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _arrow(false, onPrevious),
            Expanded(
              child: Text(label, textAlign: TextAlign.center, style: AppText.display(24, AppColors.primary)),
            ),
            _arrow(true, onNext),
          ],
        ),
      );

  Widget _arrow(bool forward, VoidCallback? onTap) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5),
          child: Transform.flip(
            flipX: !forward,
            child: SempatIcon(
              AppIcons.chevron,
              size: 30,
              color: AppColors.primaryDark.withValues(alpha: onTap == null ? .3 : 1),
            ),
          ),
        ),
      );
}
