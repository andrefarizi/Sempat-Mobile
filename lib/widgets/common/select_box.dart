import 'package:flutter/material.dart';

import '../../themes/app_colors.dart';

/// Kotak pilih 20x20 bergaris oranye untuk galeri, lokasi, dan pembayaran.
class SelectBox extends StatelessWidget {
  const SelectBox({
    super.key,
    required this.selected,
    this.radius = 8,
    this.border = const Color(0xFFC34B00),
    this.fill = Colors.white,
    this.size = 20,
  });

  final bool selected;
  final double radius;
  final Color border;
  final Color fill;
  final double size;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: selected ? AppColors.secondary : fill,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: selected ? AppColors.secondary : border),
        ),
        child: selected ? Icon(Icons.check_rounded, size: size * .75, color: Colors.white) : null,
      );
}
