import 'package:flutter/material.dart';

import '../../routes/app_routes.dart';
import '../../themes/app_colors.dart';
import '../../themes/app_text_styles.dart';
import '../../utils/extensions.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/app_field.dart';
import '../../widgets/common/sempat_page.dart';
import 'auth_footer.dart';
import 'nomor_lupa_sandi_screen.dart';
import 'otp_masuk_screen.dart';
import '../../services/sempat_api.dart';
import '../../utils/validasi.dart';
import '../../widgets/common/data_view.dart';
import '../../widgets/popup/app_popup.dart';

/// Masuk dengan nomor handphone dan kata sandi.
class MasukScreen extends StatefulWidget {
  const MasukScreen({super.key});

  @override
  State<MasukScreen> createState() => _MasukScreenState();
}

class _MasukScreenState extends State<MasukScreen> {
  final _noHp = TextEditingController();
  final _sandi = TextEditingController();

  @override
  void dispose() {
    _noHp.dispose();
    _sandi.dispose();
    super.dispose();
  }

  Future<void> _lanjut() async {
    final salah = Validasi.noHp(_noHp.text) ?? Validasi.wajib(_sandi.text, 'Kata sandi');
    if (salah != null) return beriPesan(context, salah);
    PermintaanOtp? otp;
    final berhasil = await kirimAksi(
      context,
      loading: const LoadingPopup(title: 'Mengirim Kode...'),
      wait: Duration.zero,
      aksi: (api) async => otp = await api.masuk(_noHp.text, _sandi.text),
    );
    if (berhasil && mounted) await context.push<void>(OtpMasukScreen(otp: otp));
  }

  /// Saat menjadi halaman pertama (sudah pernah dibuka atau baru keluar akun), tidak ada halaman sebelumnya untuk dituju.
  bool get _adaKembali => !(ModalRoute.of(context)?.isFirst ?? false);

  @override
  Widget build(BuildContext context) => SempatPage(
        title: 'Masuk',
        titleStyle: AppText.display(32),
        titleOffset: Offset(_adaKembali ? 101 : 20, 56),
        showBack: _adaKembali,
        bottomSpace: 160,
        bottomBar: AuthFooter(
          label: 'Lanjutkan',
          style: AppButtonStyle.secondary,
          onTap: _lanjut,
          question: 'Belum Punya Akun?',
          linkLabel: 'Daftar',
          onLink: () => Navigator.of(context).pushNamed(AppRoutes.pilihPeran),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Selamat Datang\nKembali', style: AppText.display(24, AppColors.primary)),
              const SizedBox(height: 2),
              Text('Masuk untuk melanjutkan perjalananmu\nbersama SEMPAT',
                  style: AppText.bold(16, AppColors.textMuted)),
              const SizedBox(height: 18),
              LabeledField(
                label: 'Nomor Handphone',
                field: AppField(controller: _noHp, hint: '', prefix: '+62', keyboardType: TextInputType.phone, maxLength: 16),
              ),
              const SizedBox(height: 16),
              LabeledField(
                  label: 'Kata Sandi',
                  field: AppField(controller: _sandi, hint: '************', obscure: true, maxLength: 100)),
              GestureDetector(
                onTap: () => context.push(NomorLupaSandiScreen(noHp: _noHp.text)),
                child: Text('Lupa Kata Sandi', style: AppText.light(12, AppColors.primary)),
              ),
            ],
          ),
        ),
      );
}
