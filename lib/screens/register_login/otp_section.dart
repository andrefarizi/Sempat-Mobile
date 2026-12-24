import 'package:flutter/material.dart';

import '../../services/sempat_api.dart';
import '../../themes/app_colors.dart';
import '../../themes/app_text_styles.dart';
import '../../widgets/common/otp_card.dart';
import '../../widgets/popup/app_popup.dart';
import 'auth_popups.dart';

/// Keterangan nomor tujuan dan kartu kode OTP beserta kirim ulangnya.
class OtpSection extends StatelessWidget {
  const OtpSection({super.key, required this.pesan, required this.otp, required this.onOtp, required this.onKode, this.gap = 18});

  final String pesan;

  /// Null pada mode contoh.
  final PermintaanOtp? otp;

  /// Dipanggil dengan permintaan baru setelah kode dikirim ulang.
  final ValueChanged<PermintaanOtp> onOtp;
  final ValueChanged<String> onKode;
  final double gap;

  Future<void> _kirimUlang(BuildContext context) async {
    PermintaanOtp? baru;
    final berhasil = await kirimAksi(
      context,
      loading: const LoadingPopup(title: 'Mengirim Kode...'),
      wait: Duration.zero,
      aksi: (api) async => baru = await api.kirimUlangOtp(otp!),
    );
    if (!berhasil) return;
    if (baru case final baru?) onOtp(baru);
    if (context.mounted) await AuthPopups.kodeTerkirim(context);
  }

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 340,
            child: Text.rich(
              TextSpan(
                text: '$pesan ',
                style: AppText.bold(16, AppColors.textMuted),
                children: [
                  TextSpan(text: _samarkan(otp?.noHp) ?? '08xxxxxxxx', style: AppText.bold(16, AppColors.secondary)),
                ],
              ),
            ),
          ),
          SizedBox(height: gap),
          OtpCard(key: ValueKey(otp?.id), onResend: () => _kirimUlang(context), onChanged: onKode),
          if (otp?.kodeUji case final kode?)
            Padding(
              padding: const EdgeInsets.only(top: 14),
              child: Text('Mode uji, SMS belum tersambung. Kode kamu: $kode', style: AppText.light(12, AppColors.textMuted)),
            ),
        ],
      );

  /// "812 3456 7890" menjadi "0812xxxx890".
  static String? _samarkan(String? noHp) {
    if (noHp == null) return null;
    final n = '0${noHp.replaceAll(RegExp(r'\D'), '').replaceFirst(RegExp('^(62|0)'), '')}';
    return '${n.substring(0, 4)}xxxx${n.substring(n.length - 3)}';
  }
}
