import 'package:flutter/material.dart';

import '../models/user_role.dart';
import '../screens/onboarding/onboarding_screen.dart';
import '../screens/pembeli/pembeli_main_screen.dart';
import '../screens/penjual/penjual_main_screen.dart';
import '../screens/register_login/masuk_screen.dart';
import '../screens/register_login/pilih_peran_screen.dart';
import '../screens/splash/splash_screen.dart';

/// Rute utama aplikasi. Layar turunan dibuka lewat `context.push`.
class AppRoutes {
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String masuk = '/masuk';
  static const String pilihPeran = '/daftar';
  static const String penjual = '/penjual';
  static const String pembeli = '/pembeli';

  static String homeOf(UserRole role) => role == UserRole.penjual ? penjual : pembeli;

  static final Map<String, WidgetBuilder> routes = {
    splash: (_) => const SplashScreen(),
    onboarding: (_) => const OnboardingScreen(),
    masuk: (_) => const MasukScreen(),
    pilihPeran: (_) => const PilihPeranScreen(),
    penjual: (_) => const PenjualMainScreen(),
    pembeli: (_) => const PembeliMainScreen(),
  };
}
