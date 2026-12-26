import 'package:flutter/material.dart';

import '../../routes/app_routes.dart';
import '../../themes/app_colors.dart';
import '../../themes/app_text_styles.dart';
import '../../utils/app_assets.dart';
import '../../widgets/common/at.dart';
import '../../services/session_service.dart';

/// Splash: logo masuk dari kanan lalu menyatu dengan tulisan SemPat.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, this.previewProgress});

  /// Mengunci animasi pada titik tertentu (0-1), dipakai untuk pratinjau/tes.
  final double? previewProgress;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 2000));
  late final _slideIn = CurvedAnimation(parent: _controller, curve: const Interval(0, .4, curve: Curves.easeOutCubic));
  late final _merge = CurvedAnimation(parent: _controller, curve: const Interval(.55, .85, curve: Curves.easeInOut));

  @override
  void initState() {
    super.initState();
    if (widget.previewProgress != null) {
      _controller.value = widget.previewProgress!;
      return;
    }
    _mulai();
  }

  /// Sesi dipulihkan selama animasi berjalan supaya tidak menambah waktu tunggu.
  Future<void> _mulai() async {
    final sesi = SessionService.pulihkan();
    final pertamaKali = SessionService.pertamaKali();
    await _controller.forward().orCancel.catchError((_) {}, test: (e) => e is TickerCanceled);
    await Future<void>.delayed(const Duration(milliseconds: 500));
    final masuk = await sesi;
    final perkenalan = await pertamaKali;
    if (!mounted) return;
    await Navigator.of(context).pushReplacementNamed(masuk
        ? AppRoutes.homeOf(SessionService.role)
        : perkenalan
            ? AppRoutes.onboarding
            : AppRoutes.masuk);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final center = (MediaQuery.sizeOf(context).height - 874) / 2;
    return Scaffold(
      body: AnimatedBuilder(
        animation: _controller,
        builder: (_, _) {
          final dx = 315 * (1 - _slideIn.value);
          return Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              At(89 + dx, center + 342 - 34 * _merge.value,
                  w: 224, h: 190, pin: .5, child: Image.asset(AppAssets.logoMark, fit: BoxFit.contain)),
              At(
                101 + dx,
                center + 592 - 93 * _merge.value - 4,
                w: 200,
                pin: .5,
                child: Text.rich(
                  TextSpan(children: [
                    TextSpan(text: 'Sem', style: AppText.display(48, AppColors.primary).copyWith(letterSpacing: -1.92)),
                    TextSpan(text: 'Pat', style: AppText.display(48, AppColors.secondary).copyWith(letterSpacing: -1.92)),
                  ]),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  softWrap: false,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
