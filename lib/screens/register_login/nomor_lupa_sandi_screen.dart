import 'package:flutter/material.dart';

import '../../services/sempat_api.dart';
import '../../themes/app_colors.dart';
import '../../themes/app_text_styles.dart';
import '../../utils/extensions.dart';
import '../../utils/validasi.dart';
import '../../widgets/common/app_field.dart';
import '../../widgets/common/data_view.dart';
import '../../widgets/common/sempat_page.dart';
import '../../widgets/popup/app_popup.dart';
import 'auth_footer.dart';
import 'lupa_kata_sandi_screen.dart';

/// Meminta nomor handphone akun sebelum kode Lupa Kata Sandi dikirim.
class NomorLupaSandiScreen extends StatefulWidget {
  const NomorLupaSandiScreen({super.key, this.noHp = ''});

  /// Nomor yang sudah diketik di halaman masuk.
  final String noHp;

  @override
  State<NomorLupaSandiScreen> createState() => _NomorLupaSandiScreenState();
}

class _NomorLupaSandiScreenState extends State<NomorLupaSandiScreen> {
  late final _noHp = TextEditingController(text: widget.noHp);

  @override
  void dispose() {
    _noHp.dispose();
    super.dispose();
  }

  Future<void> _kirim() async {
    final salah = Validasi.noHp(_noHp.text);
    if (salah != null) return beriPesan(context, salah);
    PermintaanOtp? otp;
    final berhasil = await kirimAksi(
      context,
      loading: const LoadingPopup(title: 'Mengirim Kode...'),
      aksi: (api) async => otp = await api.lupaSandi(_noHp.text),
    );
    if (berhasil && mounted) await context.replaceWith(LupaKataSandiScreen(otp: otp));
  }

  @override
  Widget build(BuildContext context) => SempatPage(
        backOffset: const Offset(20, 56),
        bottomSpace: 160,
        bottomBar: AuthFooter(label: 'Kirim Kode', onTap: _kirim),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Lupa Kata Sandi', style: AppText.display(24, AppColors.primary)),
              const SizedBox(height: 2),
              Text('Masukkan nomor handphone akunmu. Kami akan mengirim kode verifikasi.',
                  style: AppText.bold(16, AppColors.textMuted)),
              const SizedBox(height: 18),
              LabeledField(
                label: 'Nomor Handphone',
                field: AppField(controller: _noHp, hint: '', prefix: '+62', keyboardType: TextInputType.phone, maxLength: 16),
              ),
            ],
          ),
        ),
      );
}
