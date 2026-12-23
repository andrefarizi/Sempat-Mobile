import 'package:flutter/material.dart';

/// Bayangan dari Figma. Nilai blur Figma sama dengan blurRadius Flutter.
abstract final class AppShadows {
  static BoxShadow _s(double y, double blur, double opacity, [double x = 0]) =>
      BoxShadow(offset: Offset(x, y), blurRadius: blur, color: Colors.black.withValues(alpha: opacity));

  static final button = [_s(2, 4, .15)];
  static final soft = [_s(4, 4, .05)];
  static final floating = [_s(4, 4, .10)];
  static final option = [_s(2, 2, .10)];
  static final filter = [_s(4, 4, .15)];
  static final hint = [_s(4, 4, .25)];

  static final sheet = [_s(-5, 4, .05)];
  static final sheetStrong = [_s(-5, 4, .15)];
  static final panel = [_s(-4, 4, .15)];
  static final tabBody = [_s(-4, 4, .05)];
  static final navPembeli = [_s(-4, 4, .10)];

  static final navPenjual = [_s(10, 22, .10), _s(40, 40, .09), _s(90, 54, .05), _s(159, 64, .01), _s(-4, 4, .10)];
  static final otpCard = [_s(5, 10, .10), _s(18, 18, .09), _s(41, 24, .05), _s(73, 29, .01), _s(-4, 4, .05)];
  static final category = [_s(2, 5, .10), _s(10, 10, .09), _s(22, 13, .05), _s(38, 15, .01)];
  static final foodCard = [_s(3, 8, .04), _s(14, 14, .03), _s(31, 18, .02), _s(55, 22, .01)];
  static final infoCard = [_s(8, 19, .06), _s(34, 34, .05), _s(76, 46, .03), _s(135, 54, .01), _s(-4, 4, .05)];
  static final cover = [_s(6, 14, .10), _s(26, 26, .09), _s(58, 35, .05), _s(104, 42, .01)];
  static final recipient = [_s(4, 10, .06), _s(18, 18, .05), _s(40, 24, .03), _s(72, 29, .01), _s(-4, 4, .05)];
  static final location = [_s(2, 4, .06), _s(7, 7, .05), _s(16, 9, .03), _s(28, 11, .01)];
  static final tile = [_s(4, 9, .04, -1), _s(17, 17, .03, -2), _s(38, 23, .02, -5), _s(68, 27, .01, -10), _s(-2, 4, .05)];
  static final small = [_s(3, 6, .06), _s(12, 12, .05), _s(26, 16, .03), _s(46, 18, .01), _s(-2, 4, .05)];
  static final wide = [_s(4, 10, .02, -2), _s(17, 19, .02, -7), _s(39, 25, .01, -16), _s(-2, 4, .05)];
}
