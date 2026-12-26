import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'routes/app_routes.dart';
import 'themes/app_theme.dart';
import 'utils/constants.dart';
import 'widgets/common/design_scale.dart';
import 'services/session_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SessionService.hubungkan(AppConstants.apiUrl, onSesiHabis: _sesiHabis);
  runApp(const SempatApp());
}

/// Sesi ditolak server, misalnya setelah kata sandi diganti: kembali ke halaman masuk.
void _sesiHabis() {
  SempatApp.navigator.currentState
    ?..pushNamedAndRemoveUntil(AppRoutes.onboarding, (_) => false)
    ..pushNamed(AppRoutes.masuk);
}

class SempatApp extends StatelessWidget {
  const SempatApp({super.key});

  static final navigator = GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: AppConstants.appName,
        navigatorKey: navigator,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        initialRoute: AppRoutes.splash,
        routes: AppRoutes.routes,
        builder: (_, child) => AnnotatedRegion<SystemUiOverlayStyle>(
          value: AppTheme.overlayDark,
          child: DesignScale(child: child!),
        ),
      );
}
