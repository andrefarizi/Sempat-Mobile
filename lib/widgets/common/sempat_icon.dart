import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Ikon SVG dari `assets/icons`.
class SempatIcon extends StatelessWidget {
  const SempatIcon(this.name, {super.key, this.size = 24, this.height, this.color, this.gradient});

  final String name;
  final double size;
  final double? height;

  /// Null berarti memakai warna asli SVG (contoh: ikon bank).
  final Color? color;
  final Gradient? gradient;

  @override
  Widget build(BuildContext context) {
    final tint = gradient != null ? Colors.white : color;
    final icon = SvgPicture.asset(
      'assets/icons/$name.svg',
      width: size,
      height: height ?? size,
      colorFilter: tint == null ? null : ColorFilter.mode(tint, BlendMode.srcIn),
    );
    if (gradient == null) return icon;
    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (rect) => gradient!.createShader(rect),
      child: icon,
    );
  }
}
