import 'package:flutter/material.dart';

import '../../themes/app_colors.dart';
import '../../themes/app_text_styles.dart';
import '../../utils/extensions.dart';
import '../../widgets/common/app_button.dart';

/// Tombol utama di bawah halaman (y = 736) beserta tautan akun opsional.
class AuthFooter extends StatelessWidget {
  const AuthFooter({
    super.key,
    required this.label,
    required this.onTap,
    this.style = AppButtonStyle.primary,
    this.question,
    this.linkLabel,
    this.onLink,
  });

  final String label;
  final VoidCallback? onTap;
  final AppButtonStyle style;
  final String? question;
  final String? linkLabel;
  final VoidCallback? onLink;

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.fromLTRB(20, 0, 20, 60 + context.bottomExtra),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppButton(label, style: style, onTap: onTap),
            SizedBox(
              height: 24,
              child: question == null
                  ? null
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(question!, style: AppText.light(12)),
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: onLink,
                          child: Text(linkLabel!, style: AppText.bold(16, AppColors.primary)),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      );
}
