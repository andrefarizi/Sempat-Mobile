import 'package:flutter/widgets.dart';

import '../../utils/extensions.dart';

/// Posisi absolut di dalam [Stack] memakai koordinat Figma (x, y, w, h).
///
/// Pada layar yang lebih lebar dari frame Figma, [pin] menentukan bagian ruang
/// tambahan yang menggeser posisi (0 kiri, .5 tengah, 1 kanan) dan [grow]
/// bagian yang menambah lebar.
class At extends StatelessWidget {
  const At(this.x, this.y, {super.key, this.w, this.h, this.pin = 0, this.grow = 0, required this.child});

  final double x;
  final double y;
  final double? w;
  final double? h;
  final double pin;
  final double grow;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final extra = context.extraWidth;
    return Positioned(
      left: x + extra * pin,
      top: y,
      width: w == null ? null : w! + extra * grow,
      height: h,
      child: child,
    );
  }
}
