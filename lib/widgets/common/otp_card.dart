import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../themes/app_colors.dart';
import '../../themes/app_shadows.dart';
import '../../themes/app_text_styles.dart';
import 'at.dart';
import '../../utils/extensions.dart';

/// Kartu 362x215 berisi lima kotak kode OTP.
class OtpCard extends StatefulWidget {
  const OtpCard({super.key, required this.onResend, this.onChanged});

  final VoidCallback onResend;
  final ValueChanged<String>? onChanged;

  static const int length = 5;

  @override
  State<OtpCard> createState() => _OtpCardState();
}

class _OtpCardState extends State<OtpCard> {
  final _controller = TextEditingController();
  final _focus = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Container(
        width: context.fluid(362),
        height: 215,
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(12),
          boxShadow: AppShadows.otpCard,
        ),
        child: Stack(
          children: [
            At(0, 16,
                w: 362,
                grow: 1,
                child: Text('Masukkan Kode', textAlign: TextAlign.center, style: AppText.bold(20, AppColors.black))),
            for (var i = 0; i < OtpCard.length; i++)
              At(
                28.0 + 63 * i,
                70,
                w: 54,
                pin: .2 * i,
                grow: .2,
                h: 74,
                child: Container(
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: AppColors.primarySoft, borderRadius: BorderRadius.circular(6)),
                  child: ValueListenableBuilder(
                    valueListenable: _controller,
                    builder: (_, value, _) => Text(
                      i < value.text.length ? value.text[i] : '',
                      style: AppText.display(24, AppColors.primaryDeep),
                    ),
                  ),
                ),
              ),
            // Satu isian transparan menampung seluruh kode.
            At(
              28,
              70,
              w: 306,
              grow: 1,
              h: 74,
              child: Opacity(
                opacity: 0,
                // Isiannya tak terlihat, tetapi tetap harus terbaca pembaca layar.
                alwaysIncludeSemantics: true,
                child: TextField(
                  controller: _controller,
                  focusNode: _focus,
                  showCursor: false,
                  enableInteractiveSelection: false,
                  keyboardType: TextInputType.number,
                  maxLines: null,
                  expands: true,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(OtpCard.length),
                  ],
                  onChanged: (v) {
                    widget.onChanged?.call(v);
                    if (v.length == OtpCard.length) _focus.unfocus();
                  },
                ),
              ),
            ),
            At(28, 153, child: Text('Belum Menerima Kode?', style: AppText.light(12))),
            Positioned(
              right: 28,
              top: 150,
              child: GestureDetector(
                onTap: widget.onResend,
                child: Text('Kirim Ulang', style: AppText.bold(16, AppColors.primary)),
              ),
            ),
          ],
        ),
      );
}
