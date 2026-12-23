import 'package:flutter/material.dart';

/// Palet warna SEMPAT sesuai Design System di Figma.
abstract final class AppColors {
  static const background = Color(0xFFF9FFFE);
  static const surface = Color(0xFFFDFFFF);
  static const sheet = Color(0xFFFEFFFF);
  static const statusBar = Color(0xFFF8FAFC);
  static const chatBackground = Color(0xFFE0E6E5);

  static const primary = Color(0xFF19C6B2);
  static const primaryDark = Color(0xFF139586);
  static const primaryDeep = Color(0xFF09453E);
  static const primaryLight = Color(0xFFE8F9F7);
  static const primarySoft = Color(0xFFB8EDE7);
  static const badge = Color(0xFFDDF6F3);
  static const gradientStart = Color(0xFF6EFFEE);

  static const secondary = Color(0xFFFD8617);
  static const secondarySoft = Color(0xFFFED9B7);
  static const cream = Color(0xFFFFF3E8);
  static const process = Color(0xFF2199EF);
  static const onSale = Color(0xFF19A6C6);
  static const danger = Color(0xFFEF472D);
  static const hangUp = Color(0xFFEF462D);

  static const black = Color(0xFF000000);
  static const text = Color(0xFF212121);
  static const textStrong = Color(0xFF1E1E1E);
  static const textMuted = Color(0xFF7D7B7B);
  static const textSoft = Color(0xFF575959);

  static const field = Color(0xFFDEDEDE);
  static const searchField = Color(0xFFE9E9E9);
  static const placeholder = Color(0xFFDCDCDC);
  static const line = Color(0xFFD9D9D9);
  static const chatLine = Color(0xFFC7CCCB);
  static const filterLine = Color(0xFFBBBFBF);
  static const loading = Color(0xFF25C8A8);

  static const headerGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [gradientStart, primary],
  );
}
