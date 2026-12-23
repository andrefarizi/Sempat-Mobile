import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'constants.dart';

extension SempatContext on BuildContext {
  /// Pergeseran ke bawah bila status bar perangkat lebih tinggi dari desain (54).
  double get topShift => math.max(0, MediaQuery.paddingOf(this).top - 54);

  /// Tambahan ruang bawah untuk navigasi 3 tombol Android.
  double get bottomExtra => math.max(0, MediaQuery.paddingOf(this).bottom - 26);

  /// Ruang lebar di luar frame Figma 402. Nol di ponsel sempit.
  double get extraWidth => math.max(0, MediaQuery.sizeOf(this).width - AppConstants.designWidth);

  /// Selisih tinggi layar dengan frame Figma 874. Negatif di ponsel pendek.
  double get heightDelta =>
      MediaQuery.sizeOf(this).height - AppConstants.designHeight - topShift - bottomExtra;

  /// Lebar Figma ditambah bagian [grow] dari [extraWidth].
  double fluid(double width, [double grow = 1]) => width + extraWidth * grow;

  Future<T?> push<T>(Widget page) => Navigator.of(this).push<T>(MaterialPageRoute(builder: (_) => page));

  Future<void> replaceWith(Widget page) =>
      Navigator.of(this).pushReplacement<void, void>(MaterialPageRoute(builder: (_) => page));

  Future<void> resetTo(Widget page) => Navigator.of(this)
      .pushAndRemoveUntil<void>(MaterialPageRoute(builder: (_) => page), (_) => false);

  void pop<T>([T? result]) => Navigator.of(this).pop<T>(result);
}
