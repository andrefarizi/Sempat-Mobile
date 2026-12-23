import 'package:flutter/material.dart';

import '../../themes/app_colors.dart';
import '../../themes/app_shadows.dart';
import '../../themes/app_text_styles.dart';
import 'at.dart';
import '../../utils/extensions.dart';

/// Kartu 362 bergaris teal dengan ikon 61x67, judul, dan isi.
class NotificationCard extends StatelessWidget {
  const NotificationCard({
    super.key,
    required this.image,
    required this.title,
    this.highlight,
    required this.message,
    this.messageSpans,
    this.height = 97,
    this.radius = 12,
  });

  final String image;
  final String title;

  /// Bagian awal pesan yang diberi warna teal.
  final String? highlight;
  final String message;

  /// Pengganti [message] untuk teks campuran.
  final List<InlineSpan>? messageSpans;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) => Container(
        width: context.fluid(362),
        height: height,
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: AppColors.primary),
          boxShadow: AppShadows.soft,
        ),
        child: Stack(
          children: [
            At(17, 14, w: 61, h: 67, child: Image.asset(image)),
            At(106, 15,
                w: 244,
                grow: 1,
                child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.bold(16, AppColors.primaryDark))),
            At(106, 39,
                w: 244,
                grow: 1,
                child: Text.rich(
                  maxLines: ((height - 42) / 21).floor(),
                  overflow: TextOverflow.ellipsis,
                  TextSpan(
                    style: AppText.book(14),
                    children: messageSpans ??
                        [
                          if (highlight != null)
                            TextSpan(text: highlight, style: AppText.book(14, AppColors.primary)),
                          TextSpan(text: message),
                        ],
                  ),
                )),
          ],
        ),
      );
}
