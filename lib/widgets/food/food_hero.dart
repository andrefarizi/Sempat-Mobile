import 'package:flutter/material.dart';

import '../../themes/app_shadows.dart';
import '../../themes/app_text_styles.dart';
import '../common/at.dart';
import 'food_photo.dart';
import '../../utils/extensions.dart';

/// Foto besar 360x280 di halaman Detail Pangan. [badge] tampil di kanan atas.
class FoodHero extends StatelessWidget {
  const FoodHero({super.key, required this.foto, required this.kategori, required this.nama, required this.badge});

  final String foto;
  final String kategori;
  final String nama;

  /// Berupa [At].
  final Widget badge;

  @override
  Widget build(BuildContext context) => Container(
        width: context.fluid(360),
        height: 280,
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), boxShadow: AppShadows.cover),
        child: Stack(
          children: [
            FoodPhoto(foto, slot: PhotoSlot.hero, radius: 12, width: context.fluid(360)),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment(0, 1.21),
                    colors: [Color(0x00000000), Colors.black],
                  ),
                ),
              ),
            ),
            At(20, 205, child: Text(kategori, style: AppText.light(16, Colors.white))),
            At(19, 222,
                w: 325, grow: 1, child: Text(nama, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.display(32, Colors.white))),
            badge,
          ],
        ),
      );
}
