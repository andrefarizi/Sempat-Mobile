import 'package:flutter/material.dart';

import '../../services/sempat_api.dart';
import '../../themes/app_colors.dart';
import '../../themes/app_text_styles.dart';
import '../../utils/extensions.dart';
import '../../widgets/common/data_view.dart';
import '../../widgets/common/otp_card.dart';
import '../../widgets/common/sempat_page.dart';
import '../../widgets/popup/app_popup.dart';
import 'auth_footer.dart';
import 'kata_sandi_baru_screen.dart';
import 'otp_section.dart';

/// Verifikasi OTP untuk mengatur ulang kata sandi.
class LupaKataSandiScreen extends StatefulWidget {
  const LupaKataSandiScreen({super.key, this.otp});

  final PermintaanOtp? otp;

  @override
  State<LupaKataSandiScreen> createState() => _LupaKataSandiScreenState();
}

class _LupaKataSandiScreenState extends State<LupaKataSandiScreen> {
  late PermintaanOtp? _otp = widget.otp;
  String _kode = '';

  Future<void> _verifikasi() async {
    if (_kode.length < OtpCard.length) return beriPesan(context, 'Masukkan 5 angka kode OTP');
    String? izin;
    final berhasil = await kirimAksi(
      context,
      loading: const LoadingPopup(title: 'Memeriksa Kode...'),
      wait: Duration.zero,
      aksi: (api) async => izin = await api.verifikasiLupaSandi(_otp!, _kode),
    );
    if (berhasil && mounted) await context.replaceWith(KataSandiBaruScreen(izin: izin));
  }

  @override
  Widget build(BuildContext context) => SempatPage(
        backOffset: const Offset(20, 56),
        bottomSpace: 160,
        bottomBar: AuthFooter(label: 'Verifikasi', onTap: _verifikasi),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Lupa Kata Sandi', style: AppText.display(24, AppColors.primary)),
              const SizedBox(height: 2),
              OtpSection(
                pesan: 'Kode verifikasi Lupa Kata Sandi telah dikirim ke nomor',
                otp: _otp,
                onOtp: (v) => setState(() {
                  _otp = v;
                  _kode = '';
                }),
                onKode: (v) => _kode = v,
                gap: 16,
              ),
            ],
          ),
        ),
      );
}
