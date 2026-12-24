import 'package:flutter/material.dart';

import '../../routes/app_routes.dart';
import '../../services/sempat_api.dart';
import '../../services/session_service.dart';
import '../../themes/app_colors.dart';
import '../../themes/app_text_styles.dart';
import '../../utils/extensions.dart';
import '../../widgets/common/data_view.dart';
import '../../widgets/common/otp_card.dart';
import '../../widgets/common/sempat_page.dart';
import '../../widgets/popup/app_popup.dart';
import 'auth_footer.dart';
import 'auth_popups.dart';
import 'otp_section.dart';

/// Verifikasi kode OTP saat masuk.
class OtpMasukScreen extends StatefulWidget {
  const OtpMasukScreen({super.key, this.otp});

  final PermintaanOtp? otp;

  @override
  State<OtpMasukScreen> createState() => _OtpMasukScreenState();
}

class _OtpMasukScreenState extends State<OtpMasukScreen> {
  late PermintaanOtp? _otp = widget.otp;
  String _kode = '';

  Future<void> _submit() async {
    if (_kode.length < OtpCard.length) return beriPesan(context, 'Masukkan 5 angka kode OTP');
    final berhasil = await kirimAksi(
      context,
      loading: const LoadingPopup(title: 'Memeriksa Kode...'),
      wait: Duration.zero,
      aksi: (api) async => SessionService.simpan(await api.verifikasiMasuk(_otp!, _kode)),
    );
    if (!berhasil || !mounted) return;
    await AuthPopups.berhasilMasuk(context);
    if (!mounted) return;
    await Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.homeOf(SessionService.role), (_) => false);
  }

  Future<void> _cancel(BuildContext context) async {
    if (await AuthPopups.batalkanMasuk(context) && context.mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) => SempatPage(
        title: 'Masuk',
        titleStyle: AppText.display(32),
        titleOffset: const Offset(101, 56),
        onBack: () => _cancel(context),
        bottomSpace: 160,
        bottomBar: AuthFooter(label: 'Masuk Sekarang', onTap: _submit),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Masukkan Kode\nOTP', style: AppText.display(24, AppColors.primary)),
              const SizedBox(height: 2),
              OtpSection(
                pesan: 'Kode verifikasi telah dikirim ke nomor',
                otp: _otp,
                onOtp: (v) => setState(() {
                  _otp = v;
                  _kode = '';
                }),
                onKode: (v) => _kode = v,
              ),
            ],
          ),
        ),
      );
}
