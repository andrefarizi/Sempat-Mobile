import 'package:flutter/material.dart';

import '../../themes/app_colors.dart';
import '../../themes/app_text_styles.dart';

/// Judul bagian Bold 20 dengan isi 7px di bawahnya.
class DetailSection extends StatelessWidget {
  const DetailSection({super.key, required this.title, required this.child, this.gap = 7, this.color = AppColors.text});

  final String title;
  final Widget child;
  final double gap;
  final Color color;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [Text(title, style: AppText.bold(20, color)), SizedBox(height: gap), child],
      );
}
