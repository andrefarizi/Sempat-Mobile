import 'package:flutter/material.dart';

import '../../routes/app_routes.dart';
import '../../themes/app_colors.dart';
import '../../themes/app_text_styles.dart';
import '../../widgets/common/app_field.dart';
import '../../widgets/common/sempat_page.dart';
import 'auth_footer.dart';
import 'auth_popups.dart';
import '../../utils/validasi.dart';
import '../../widgets/common/data_view.dart';
import '../../widgets/popup/app_popup.dart';

/// Membuat kata sandi baru setelah verifikasi OTP.
class KataSandiBaruScreen extends StatefulWidget {
  const KataSandiBaruScreen({super.key, this.izin});

  /// Izin sekali pakai dari verifikasi OTP.
  final String? izin;

  @override
  State<KataSandiBaruScreen> createState() => _KataSandiBaruScreenState();
}

class _KataSandiBaruScreenState extends State<KataSandiBaruScreen> {
  final _sandi = TextEditingController();
  final _ulang = TextEditingController();

  @override
  void dispose() {
    _sandi.dispose();
    _ulang.dispose();
    super.dispose();
  }

  Future<void> _save(BuildContext context) async {
    final salah = Validasi.sandi(_sandi.text) ?? Validasi.ulangSandi(_ulang.text, _sandi.text);
    if (salah != null) return beriPesan(context, salah);
    final berhasil = await kirimAksi(
      context,
      loading: const LoadingPopup(title: 'Menyimpan...'),
      wait: Duration.zero,
      aksi: (api) => api.sandiBaru(widget.izin!, _sandi.text),
    );
    if (!berhasil || !context.mounted) return;
    await AuthPopups.berhasilUbahSandi(context);
    if (!context.mounted) return;
    await Navigator.of(context)
        .pushNamedAndRemoveUntil(AppRoutes.masuk, ModalRoute.withName(AppRoutes.onboarding));
  }

  @override
  Widget build(BuildContext context) => SempatPage(
        backOffset: const Offset(20, 56),
        bottomSpace: 160,
        bottomBar: AuthFooter(label: 'Simpan Kata Sandi', onTap: () => _save(context)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Buat Kata Sandi\nBaru', style: AppText.display(24, AppColors.primary)),
              const SizedBox(height: 2),
              SizedBox(
                width: 340,
                child: Text('Buat kata sandi baru untuk mengamankan akunmu',
                    style: AppText.bold(16, AppColors.textMuted)),
              ),
              const SizedBox(height: 34),
              LabeledField(
                  label: 'Kata Sandi Baru',
                  field: AppField(controller: _sandi, hint: '**************', obscure: true, maxLength: 100)),
              const SizedBox(height: 16),
              LabeledField(
                  label: 'Konfirmasi Kata Sandi',
                  field: AppField(controller: _ulang, hint: '**************', obscure: true, maxLength: 100)),
            ],
          ),
        ),
      );
}
