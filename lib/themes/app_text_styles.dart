import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Gaya teks SEMPAT. Seluruh teks di desain memakai line height 150%.
///
/// `letterSpacing` kecil menyamakan lebar font pengganti dengan Maison Neue.
/// Set ke 0 bila font asli sudah dipasang.
abstract final class AppText {
  static const bodyFamily = 'SempatBody';
  static const displayFamily = 'SempatDisplay';

  /// Maison Neue Extended ExtraBold: judul halaman dan harga.
  static TextStyle display(double size, [Color color = AppColors.text]) =>
      _style(displayFamily, FontWeight.w800, size, color, 0);

  /// Maison Neue Bold.
  static TextStyle bold(double size, [Color color = AppColors.text]) =>
      _style(bodyFamily, FontWeight.w700, size, color, 0.006);

  /// Maison Neue Book.
  static TextStyle book(double size, [Color color = AppColors.text]) =>
      _style(bodyFamily, FontWeight.w400, size, color, -0.001);

  /// Maison Neue Light.
  static TextStyle light(double size, [Color color = AppColors.text]) =>
      _style(bodyFamily, FontWeight.w300, size, color, 0.019);

  static TextStyle poppins(double size, FontWeight weight, [Color color = AppColors.black]) =>
      _style('Poppins', weight, size, color, 0);

  static TextStyle _style(String family, FontWeight weight, double size, Color color, double spacing) =>
      TextStyle(
        fontFamily: family,
        fontWeight: weight,
        fontSize: size,
        color: color,
        height: 1.5,
        letterSpacing: size * spacing,
        leadingDistribution: TextLeadingDistribution.even,
        decorationColor: color,
      );
}
