import 'package:flutter/material.dart';

import '../../routes/app_routes.dart';
import '../../themes/app_colors.dart';
import '../../themes/app_text_styles.dart';
import '../../utils/app_assets.dart';
import '../../utils/extensions.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/at.dart';
import '../../widgets/common/back_pill.dart';
import '../../widgets/common/sempat_page.dart';

class _OnboardingData {
  const _OnboardingData(this.image, this.rect, this.title, this.body, this.titleTop);

  final String image;
  final Rect rect;
  final String title;
  final String body;
  final double titleTop;
}

/// Tiga halaman perkenalan sebelum masuk atau mendaftar.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, this.initialPage = 0});

  final int initialPage;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const _pages = [
    _OnboardingData(
      AppAssets.onboarding1,
      Rect.fromLTWH(48, 206, 306, 263),
      'Setiap Pangan\nPunya Kesempatan',
      'Jangan biarkan pangan layak konsumsi berakhir menjadi limbah',
      505,
    ),
    _OnboardingData(
      AppAssets.onboarding2,
      Rect.fromLTWH(92, 221, 217, 228),
      'Foto Kenali \nSalurkan',
      'Cukup foto pangan, SEMPAT membantu menentukan pilihan terbaik',
      485,
    ),
    _OnboardingData(
      AppAssets.onboarding3,
      Rect.fromLTWH(71, 200, 260, 252),
      'Pangan Tepat\nManfaat Hebat',
      'Temukan pembeli atau penerima yang tepat di sekitar Anda',
      488,
    ),
  ];

  late final _controller = PageController(initialPage: widget.initialPage);
  late int _page = widget.initialPage;

  void _go(int page) =>
      _controller.animateToPage(page, duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shift = context.topShift;
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            top: shift,
            child: PageView.builder(
              controller: _controller,
              itemCount: _pages.length,
              onPageChanged: (i) => setState(() => _page = i),
              itemBuilder: (_, i) => _OnboardingPage(data: _pages[i], index: i, count: _pages.length),
            ),
          ),
          const Positioned(left: 0, right: 0, top: 0, child: StatusStrip()),
          At(142, 92 + shift, pin: .5, w: 117, h: 28, child: Image.asset(AppAssets.logoHorizontal, fit: BoxFit.contain)),
          if (_page > 0) At(20, 140 + shift, child: BackPill(onTap: () => _go(_page - 1))),
          if (_page < _pages.length - 1)
            At(320, 140 + shift, pin: 1, child: BackPill(forward: true, onTap: () => _go(_page + 1))),
          Positioned(
            left: 20,
            right: 20,
            bottom: 60 + context.bottomExtra,
            child: Column(
              children: [
                AppButton('Masuk', onTap: () => Navigator.of(context).pushNamed(AppRoutes.masuk)),
                const SizedBox(height: 11),
                AppButton(
                  'Daftar/Buat Akun',
                  style: AppButtonStyle.secondary,
                  onTap: () => Navigator.of(context).pushNamed(AppRoutes.pilihPeran),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OnboardingPage extends StatelessWidget {
  const _OnboardingPage({required this.data, required this.index, required this.count});

  final _OnboardingData data;
  final int index;
  final int count;

  // Isi halaman berada di antara tombol panah dan tombol Masuk.
  static const _top = 190.0;
  static const _height = 472.0;

  @override
  Widget build(BuildContext context) {
    final delta = context.heightDelta;
    // Ponsel tinggi: isi digeser ke tengah. Ponsel pendek: isi dikecilkan.
    final scale = ((_height + 17 + delta) / _height).clamp(.4, 1.0);
    return Transform.translate(
      offset: Offset(0, delta > 0 ? delta * .4 : 0),
      child: Transform.scale(
        scale: scale,
        alignment: Alignment.topCenter,
        origin: const Offset(0, _top),
        child: _content(context),
      ),
    );
  }

  Widget _content(BuildContext context) => Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fromRect(rect: data.rect.translate(context.extraWidth / 2, 0), child: Image.asset(data.image, fit: BoxFit.contain)),
          Positioned(
            left: 20,
            right: 20,
            top: data.titleTop,
            child: Text(data.title,
                textAlign: TextAlign.center, style: AppText.display(24, const Color(0xFF0C0C0C))),
          ),
          At(48, data.titleTop + 80,
              w: 306,
              pin: .5,
              child: Text(data.body, textAlign: TextAlign.center, style: AppText.bold(16, AppColors.textMuted))),
          Positioned(
            left: 0,
            right: 0,
            top: data.titleTop + 147,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < count; i++)
                  Container(
                    width: i == index ? 19 : 8,
                    height: 8,
                    margin: EdgeInsets.only(right: i == count - 1 ? 0 : 6),
                    decoration: BoxDecoration(
                      color: i == index ? AppColors.secondary : AppColors.field,
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
              ],
            ),
          ),
        ],
      );
}
