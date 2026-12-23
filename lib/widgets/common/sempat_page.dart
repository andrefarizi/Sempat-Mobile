import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../themes/app_colors.dart';
import '../../themes/app_shadows.dart';
import '../../themes/app_text_styles.dart';
import '../../themes/app_theme.dart';
import '../../utils/extensions.dart';
import 'at.dart';
import 'back_pill.dart';

/// Kerangka halaman: strip status bar, header tetap, isi yang dapat digulir,
/// dan [bottomBar] / [overlay] yang menempel di bawah.
///
/// Isi ([child]) dimulai tepat di bawah [headerHeight], dihitung dari atas
/// frame Figma.
class SempatPage extends StatelessWidget {
  const SempatPage({
    super.key,
    this.title,
    this.titleStyle,
    this.titleOffset = const Offset(99, 62),
    this.backOffset = const Offset(20, 60),
    this.showBack = true,
    this.onBack,
    this.headerHeight = 106,
    this.headerChildren = const [],
    this.headerColor = AppColors.background,
    required this.child,
    this.bottomSpace = 40,
    this.bottomBar,
    this.overlay = const [],
    this.background = AppColors.background,
    this.onRefresh,
  });

  final String? title;
  final TextStyle? titleStyle;
  final Offset titleOffset;
  final Offset backOffset;
  final bool showBack;
  final VoidCallback? onBack;
  final double headerHeight;
  final List<Widget> headerChildren;
  final Color headerColor;
  final Widget child;
  final double bottomSpace;
  final Widget? bottomBar;
  final List<Widget> overlay;
  final Color background;

  /// Dijalankan saat halaman ditarik ke bawah.
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    final shift = context.topShift;
    // Panel bawah disembunyikan saat keyboard terbuka agar isian tetap terlihat.
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    return PopScope(
      canPop: onBack == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) onBack?.call();
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: AppTheme.overlayDark,
        child: Scaffold(
          backgroundColor: background,
          body: Stack(
            children: [
              Positioned.fill(
                child: _refreshable(
                  shift,
                  SingleChildScrollView(
                    physics: onRefresh == null ? null : const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.only(top: headerHeight + shift, bottom: bottomSpace + context.bottomExtra),
                    child: SizedBox(width: double.infinity, child: child),
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                height: headerHeight + shift,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned.fill(child: ColoredBox(color: headerColor)),
                    const Positioned(left: 0, right: 0, top: 0, child: StatusStrip()),
                    Positioned.fill(
                      top: shift,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          if (showBack) At(backOffset.dx, backOffset.dy, child: BackPill(onTap: onBack)),
                          if (title != null)
                            At(titleOffset.dx, titleOffset.dy,
                                child: Text(title!, style: titleStyle ?? AppText.display(24))),
                          ...headerChildren,
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (bottomBar != null && !keyboardOpen) Positioned(left: 0, right: 0, bottom: 0, child: bottomBar!),
              if (!keyboardOpen) ...overlay,
            ],
          ),
        ),
      ),
    );
  }

  Widget _refreshable(double shift, Widget scroll) => onRefresh == null
      ? scroll
      : RefreshIndicator(
          color: AppColors.primary,
          backgroundColor: AppColors.sheet,
          edgeOffset: headerHeight + shift,
          onRefresh: onRefresh!,
          child: scroll,
        );
}


/// Latar status bar (#F8FAFC) setinggi 54 seperti di Figma.
class StatusStrip extends StatelessWidget {
  const StatusStrip({super.key});

  @override
  Widget build(BuildContext context) => ColoredBox(
        color: AppColors.statusBar,
        child: SizedBox(width: double.infinity, height: 54 + context.topShift),
      );
}

/// Panel putih yang menempel di bawah layar (r12 di atas).
class BottomPanel extends StatelessWidget {
  const BottomPanel({
    super.key,
    this.height = 130,
    required this.child,
    this.radius = 12,
    this.shadow,
  });

  final double height;
  final Widget child;
  final double radius;
  final List<BoxShadow>? shadow;

  @override
  Widget build(BuildContext context) => Container(
        height: height + context.bottomExtra,
        decoration: BoxDecoration(
          color: AppColors.sheet,
          borderRadius: BorderRadius.vertical(top: Radius.circular(radius)),
          boxShadow: shadow ?? AppShadows.sheet,
        ),
        child: child,
      );
}
