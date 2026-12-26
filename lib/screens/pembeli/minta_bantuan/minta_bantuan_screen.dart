import 'package:flutter/material.dart';

import '../../../services/session_service.dart';
import '../../../themes/app_colors.dart';
import '../../../themes/app_shadows.dart';
import '../../../themes/app_text_styles.dart';
import '../../../utils/app_assets.dart';
import '../../../utils/extensions.dart';
import '../../../widgets/common/app_button.dart';
import '../../../widgets/common/app_dropdown.dart';
import '../../../widgets/common/app_field.dart';
import '../../../widgets/common/at.dart';
import '../../../widgets/common/photo_box.dart';
import '../../../widgets/common/sempat_page.dart';
import '../../../widgets/popup/app_popup.dart';
import '../../shared/camera_screen.dart';
import '../pembeli_main_screen.dart';
import '../pembeli_popups.dart';
import '../../../utils/validasi.dart';
import '../../../widgets/common/data_view.dart';

/// Form pengajuan bantuan pangan beserta bukti kebutuhan.
class MintaBantuanScreen extends StatefulWidget {
  const MintaBantuanScreen({super.key, this.initialPhoto});

  final String? initialPhoto;

  @override
  State<MintaBantuanScreen> createState() => _MintaBantuanScreenState();
}

class _MintaBantuanScreenState extends State<MintaBantuanScreen> {
  static const _mewakili = ['Individu', 'Yayasan', 'Kelompok'];
  static const _contoh = [
    (AppAssets.buktiGubuk, Rect.fromLTWH(-97, 0, 245, 140), 'kondisi\ntempat tinggal'),
    (AppAssets.buktiYayasan, Rect.fromLTWH(-68, -7.8, 245, 183.7), 'Foto Bangunan\nYayasan'),
    (AppAssets.buktiSurat, Rect.fromLTWH(-97, -52.5, 245, 245), 'surat keterangan \nrelevan'),
  ];

  late String? _photo = widget.initialPhoto;
  String _wakil = _mewakili.first;
  late final _nama = TextEditingController(text: SessionService.pengguna?.nama);
  final _alasan = TextEditingController();

  @override
  void dispose() {
    _nama.dispose();
    _alasan.dispose();
    super.dispose();
  }

  Future<void> _takePhoto() async {
    final photo = await ambilFoto(context, scene: AppAssets.buktiYayasan);
    if (photo != null && mounted) setState(() => _photo = photo);
  }

  Future<void> _cancel() async {
    if (await confirmPopup(context, PembeliPopups.batalPengajuan) && mounted) context.pop();
  }

  Future<void> _submit() async {
    final salah = Validasi.wajib(_nama.text, 'Nama') ?? Validasi.wajib(_alasan.text, 'Alasan membutuhkan bantuan');
    if (salah != null) return beriPesan(context, salah);
    final berhasil = await kirimAksi(
      context,
      loading: const LoadingPopup(title: 'Mengirim Pengajuan...'),
      wait: Duration.zero,
      aksi: (api) => api.ajukanBantuan(
        nama: _nama.text.trim(),
        mewakili: _wakil,
        alasan: _alasan.text.trim(),
        berkasBukti: _photo!,
      ),
    );
    if (!berhasil || !mounted) return;
    SessionService.bantuan = StatusBantuan.diajukan;
    final lihat = await confirmPopup(context, PembeliPopups.pengajuanDikirim);
    if (mounted) {
      await context.resetTo(PembeliMainScreen(initialIndex: lihat ? 2 : 0, bantuanTab: true));
    }
  }

  @override
  Widget build(BuildContext context) => SempatPage(
        title: 'Ajukan Bantuan Pangan',
        titleStyle: AppText.bold(20),
        titleOffset: const Offset(95, 65),
        backOffset: const Offset(16, 60),
        onBack: _cancel,
        bottomSpace: _photo == null ? 265 : 160,
        bottomBar: _photo == null
            ? null
            : BottomPanel(
                child: Stack(
                  children: [
                    At(20, 19, w: 362, grow: 1, child: AppButton('Ajukan Bantuan Pangan', onTap: _submit)),
                    At(20, 79,
                        w: 362,
                        grow: 1,
                        child: Text('Data dan bukti akan digunakan untuk proses\nverifikasi bantuan',
                            textAlign: TextAlign.center, style: AppText.light(12, AppColors.black))),
                  ],
                ),
              ),
        child: Padding(
          padding: const EdgeInsets.only(left: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Ceritakan kebutuhanmu agar SEMPAT dapat membantu\nmenyalurkan pangan yang sesuai',
                  style: AppText.book(14, AppColors.black)),
              const SizedBox(height: 12),
              LabeledField(
                  label: 'Nama Kamu ',
                  field: AppField(controller: _nama, width: 362, hint: 'Masukkan Nama', maxLength: 60)),
              const SizedBox(height: 16),
              Text('Kamu Mewakili', style: AppText.bold(16, AppColors.black)),
              SizedBox(
                width: context.fluid(362),
                child: AppDropdown(
                  options: _mewakili,
                  value: _wakil,
                  onChanged: (v) => setState(() => _wakil = v),
                ),
              ),
              const SizedBox(height: 16),
              LabeledField(
                label: 'Alasan Membutuhkan Bantuan',
                field: AppField(
                  controller: _alasan,
                  maxLength: 1000,
                  width: 362,
                  height: 117,
                  multiline: true,
                  hint: 'Ceritakan secara singkat kebutuhan panganmu...',
                ),
              ),
              const SizedBox(height: 16),
              Text('Bukti Kebutuhan', style: AppText.bold(16, AppColors.black)),
              Text('Unggah bukti yang menunjukkan kebutuhan\nbantuan pangan', style: AppText.book(14)),
              PhotoBox(
                label: 'Unggah Bukti',
                photo: _photo,
                width: 366,
                alignment: Alignment.center,
                onTap: _takePhoto,
              ),
              const SizedBox(height: 19),
              Text('Contoh Bukti', style: AppText.bold(18)),
              const SizedBox(height: 11),
              Row(
                children: [
                  for (final (image, crop, label) in _contoh)
                    Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: _ContohBukti(image: image, crop: crop, label: label),
                    ),
                ],
              ),
            ],
          ),
        ),
      );
}

class _ContohBukti extends StatelessWidget {
  const _ContohBukti({required this.image, required this.crop, required this.label});

  final String image;

  /// Posisi foto di dalam kartu 113x140.
  final Rect crop;
  final String label;

  @override
  Widget build(BuildContext context) {
    final zoom = context.fluid(113, 1 / 3) / 113;
    return Container(
        width: context.fluid(113, 1 / 3),
        height: 140,
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(24), boxShadow: AppShadows.cover),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Positioned(
                left: crop.left * zoom,
                top: 70 + (crop.top - 70) * zoom,
                width: crop.width * zoom,
                height: crop.height * zoom,
                child: Image.asset(image, fit: BoxFit.cover),
              ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment(0, 1.34),
                    colors: [Color(0x00D9D9D9), Colors.black],
                  ),
                ),
              ),
              At(8, 100, child: Text(label, style: AppText.bold(11, Colors.white))),
            ],
          ),
        ),
      );
  }
}
