import 'package:flutter/material.dart';

import '../../themes/app_colors.dart';
import '../../themes/app_shadows.dart';
import '../../themes/app_text_styles.dart';
import '../../utils/app_assets.dart';
import '../../utils/extensions.dart';
import '../common/at.dart';
import '../common/sempat_icon.dart';

/// Navbar melayang 360x75 untuk penjual: Beranda, Pangan, Profil.
class PenjualNavBar extends StatelessWidget {
  const PenjualNavBar({super.key, required this.index, required this.onTap});

  final int index;
  final ValueChanged<int> onTap;

  static const _items = [
    (icon: AppIcons.navHomePenjual, label: 'Beranda', center: 60.5, pin: 1 / 6, size: 40.0, top: 11.0, active: 39.0),
    (icon: AppIcons.navCartPenjual, label: 'Pangan', center: 180.5, pin: .5, size: 29.0, top: 14.0, active: 39.0),
    (icon: AppIcons.navProfile, label: 'Profil', center: 301.0, pin: 5 / 6, size: 30.0, top: 14.0, active: 39.0),
  ];
  static const _circleLefts = [25.0, 151.0, 273.0];

  @override
  Widget build(BuildContext context) => Positioned(
        left: 21,
        bottom: 25 + context.bottomExtra,
        width: context.fluid(360),
        height: 75,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(36),
            boxShadow: AppShadows.navPenjual,
          ),
          child: Stack(
            children: [
              for (final (i, item) in _items.indexed) ...[
                if (i == index)
                  At(
                    _circleLefts[i],
                    8,
                    pin: item.pin,
                    w: 59,
                    h: 59,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppColors.primarySoft,
                        shape: BoxShape.circle,
                        boxShadow: AppShadows.floating,
                      ),
                      child: Center(child: SempatIcon(item.icon, size: item.active, color: AppColors.primaryDeep)),
                    ),
                  )
                else ...[
                  At(item.center - item.size / 2, item.top,
                      pin: item.pin,
                      child: SempatIcon(item.icon, size: item.size, color: AppColors.textSoft)),
                  At(item.center - 30, i == 0 ? 45 : 43.5,
                      w: 60,
                      pin: item.pin,
                      child: Text(item.label,
                          textAlign: TextAlign.center, style: AppText.light(12, AppColors.textSoft))),
                ],
                At(item.center - 55, 0,
                    w: 110,
                    pin: item.pin - 1 / 6,
                    grow: 1 / 3,
                    h: 75,
                    child: Semantics(
                      button: true,
                      label: item.label,
                      child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: () => onTap(i)),
                    )),
              ],
            ],
          ),
        ),
      );
}

/// Navbar 402x78 untuk pembeli: Beranda, Pangan, Pesanan, Profil.
class PembeliNavBar extends StatelessWidget {
  const PembeliNavBar({super.key, required this.index, required this.onTap});

  final int index;
  final ValueChanged<int> onTap;

  static const _items = [
    (icon: AppIcons.navHome, label: 'Beranda', center: 56.0, pin: .125, size: 30.0, labelTop: 40.0, active: Rect.fromLTWH(29, -8, 60, 39)),
    (icon: AppIcons.navCart, label: 'Pangan', center: 155.5, pin: .375, size: 33.0, labelTop: 43.0, active: Rect.fromLTWH(124, -16, 60, 33)),
    (icon: AppIcons.navOrder, label: 'Pesanan', center: 246.0, pin: .625, size: 34.0, labelTop: 44.0, active: Rect.fromLTWH(225, -8, 60, 34)),
    (icon: AppIcons.navProfile, label: 'Profil', center: 337.0, pin: .875, size: 30.0, labelTop: 44.0, active: Rect.fromLTWH(311, -11, 60, 39)),
  ];

  @override
  Widget build(BuildContext context) {
    final height = 78 + context.bottomExtra;
    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      height: height + 20,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: height,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                boxShadow: AppShadows.navPembeli,
              ),
            ),
          ),
          for (final (i, item) in _items.indexed) ...[
            if (i == index)
              // active: posisi lingkaran, tingginya menyimpan ukuran ikon.
              At(
                item.active.left,
                20 + item.active.top,
                pin: item.pin,
                w: 60,
                h: 60,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                    boxShadow: AppShadows.floating,
                  ),
                  child: Center(
                    child: SempatIcon(item.icon, size: item.active.height, color: AppColors.background),
                  ),
                ),
              )
            else ...[
              At(item.center - item.size / 2, 30,
                  pin: item.pin,
                  child: SempatIcon(item.icon, size: item.size, color: AppColors.textMuted)),
              At(item.center - 32, 20 + item.labelTop,
                  w: 64,
                  pin: item.pin,
                  child: Text(item.label,
                      textAlign: TextAlign.center, style: AppText.light(12, AppColors.textMuted))),
            ],
            At(item.center - 42, 20,
                w: 84,
                pin: item.pin - .125,
                grow: .25,
                h: 78,
                child: Semantics(
                  button: true,
                  label: item.label,
                  child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: () => onTap(i)),
                )),
          ],
        ],
      ),
    );
  }
}

/// Tombol melayang "Tanya Yuk" menuju chatbot. Lebih kecil dari Figma (170x65)
/// supaya tidak menutupi isi halaman.
class TanyaYukButton extends StatelessWidget {
  const TanyaYukButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Positioned(
        right: 14,
        bottom: 94 + context.bottomExtra,
        height: 48,
        child: GestureDetector(
          onTap: onTap,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(64),
              boxShadow: AppShadows.floating,
            ),
            child: Padding(
              padding: const EdgeInsets.only(left: 12, right: 16),
              child: Row(
                children: [
                  const SempatIcon(AppIcons.ai, size: 26, color: AppColors.background),
                  const SizedBox(width: 6),
                  Text('Tanya Yuk', style: AppText.bold(15, Colors.white)),
                ],
              ),
            ),
          ),
        ),
      );
}
