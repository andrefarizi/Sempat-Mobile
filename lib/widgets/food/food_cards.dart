import 'package:flutter/material.dart';

import '../../models/pangan.dart';
import '../../themes/app_colors.dart';
import '../../themes/app_shadows.dart';
import '../../themes/app_text_styles.dart';
import '../../utils/app_assets.dart';
import '../common/at.dart';
import '../common/sempat_icon.dart';
import 'badges.dart';
import 'food_photo.dart';
import '../../utils/extensions.dart';

/// Kartu pangan milik penjual (176x264, garis teal) untuk Penjualan dan Donasi.
class SellerFoodCard extends StatelessWidget {
  const SellerFoodCard({super.key, required this.pangan, required this.status, required this.onTap, this.donasi = false, this.ribbonColor});

  final Pangan pangan;
  final StatusPangan status;
  final VoidCallback onTap;
  final bool donasi;

  /// Bila null, pita memakai warna bawaan statusnya.
  final Color? ribbonColor;

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: SizedBox(
          width: context.fluid(181, .5),
          height: donasi && pangan.penerima != null ? 281 : 264,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                width: context.fluid(176, .5),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.primary),
                    boxShadow: AppShadows.recipient,
                  ),
                ),
              ),
              At(8, 8, child: FoodPhoto(pangan.foto, slot: PhotoSlot.grid, width: context.fluid(160, .5))),
              At(8, 147, child: Text(pangan.kategori, style: AppText.light(12, AppColors.textMuted))),
              At(8, 162, w: 164, grow: .5, child: Text(pangan.nama,
                      maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.bold(18, AppColors.textStrong))),
              At(8, 186, child: Text(pangan.berat, style: AppText.bold(12, AppColors.primary))),
              if (!donasi)
                At(8, 226,
                    w: 157,
                    grow: .5,
                    child: Text(pangan.harga,
                        textAlign: TextAlign.right, style: AppText.bold(20, AppColors.primaryDark)))
              else ...[
                At(8, 213, child: Text('Penerima Donasi', style: AppText.light(12, AppColors.textMuted))),
                if (pangan.penerima == null)
                  At(8, 231,
                      w: 164,
                      grow: .5,
                      child: Text('Menunggu Konfirmasi', maxLines: 1, style: AppText.bold(14, AppColors.process)))
                else ...[
                  const At(8, 240, child: SempatIcon(AppIcons.profile, color: AppColors.text)),
                  At(32, 231, w: 128, grow: .5, child: Text(pangan.penerima!, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppText.bold(14))),
                ],
              ],
              At(69, -8, pin: .5, child: StatusRibbon.of(status, color: ribbonColor)),
            ],
          ),
        ),
      );
}

/// Kartu pangan 176x280 untuk beranda dan riwayat pembeli.
class BuyerFoodCard extends StatelessWidget {
  const BuyerFoodCard({super.key, required this.pangan, required this.onTap, this.status, this.grow = 0});

  final Pangan pangan;
  final VoidCallback onTap;

  /// Bila null, pita menampilkan jarak.
  final StatusPangan? status;

  /// Bagian ruang tambahan yang melebarkan kartu; .5 untuk grid dua kolom.
  final double grow;

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: SizedBox(
          width: context.fluid(182, grow),
          height: 280,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                width: context.fluid(176, grow),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: AppShadows.foodCard,
                  ),
                ),
              ),
              At(8, 8, child: FoodPhoto(pangan.foto, slot: PhotoSlot.grid, width: context.fluid(160, grow))),
              At(8, 147, child: Text(pangan.kategori, style: AppText.light(12, AppColors.textMuted))),
              At(8, 162,
                  w: 112,
                  grow: grow,
                  child: Text(pangan.nama,
                      maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.bold(18, AppColors.textStrong))),
              At(122, 159,
                  pin: grow,
                  w: 46,
                  child: Text(pangan.berat, textAlign: TextAlign.right, style: AppText.bold(12, AppColors.primary))),
              _Penyalur(left: 8, top: 193, width: 160, grow: grow, nama: pangan.penyalur),
              At(8, 237,
                  w: 162,
                  grow: grow,
                  child: Text(pangan.harga,
                      maxLines: 1, textAlign: TextAlign.right, style: AppText.display(24, AppColors.primaryDark))),
              switch (status) {
                null => At(92, -5, pin: grow, child: DistanceBadge(pangan.jarak)),
                StatusPangan.pengantaran => At(71, -5, pin: grow, child: StatusRibbon.of(status!, width: 111)),
                _ => At(92, -5, pin: grow, child: StatusRibbon.of(status!, width: 90)),
              },
            ],
          ),
        ),
      );
}

/// Kartu mendatar 364x160 di halaman Pangan.
class FoodListCard extends StatelessWidget {
  const FoodListCard({super.key, required this.pangan, required this.onTap});

  final Pangan pangan;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: _HorizontalCard(
          width: 364,
          height: 160,
          children: [
            At(12, 19, child: FoodPhoto(pangan.foto, slot: PhotoSlot.list, radius: 9)),
            ..._titleRow(pangan),
            _Penyalur(left: 132, top: 60, width: 220, grow: 1, nama: pangan.penyalur),
            At(131, 113, child: Text(pangan.harga, style: AppText.display(24, AppColors.primaryDark))),
            At(0, -10, child: DistanceBadge(pangan.jarak)),
          ],
        ),
      );
}

/// Kartu mendatar 367x140 di Rekomendasi Pangan.
class FoodRecommendationCard extends StatelessWidget {
  const FoodRecommendationCard({super.key, required this.pangan, required this.onTap});

  final Pangan pangan;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: _HorizontalCard(
          width: 367,
          height: 140,
          children: [
            At(12, 15, child: FoodPhoto(pangan.foto, slot: PhotoSlot.square, radius: 9)),
            ..._titleRow(pangan),
            At(132, 84, child: Text(pangan.harga, style: AppText.display(24, AppColors.primaryDark))),
          ],
        ),
      );
}

List<Widget> _titleRow(Pangan pangan) => [
      At(132, 15, child: Text(pangan.kategori, style: AppText.light(12, AppColors.textMuted))),
      At(132, 30,
          w: 160,
          grow: 1,
          child: Text(pangan.nama,
              maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.bold(18, AppColors.textStrong))),
      At(296, 23,
          pin: 1,
          w: 60, child: Text(pangan.berat, textAlign: TextAlign.right, style: AppText.bold(18, AppColors.primary))),
    ];

class _HorizontalCard extends StatelessWidget {
  const _HorizontalCard({required this.width, required this.height, required this.children});

  final double width;
  final double height;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
        width: context.fluid(width),
        height: height,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          boxShadow: AppShadows.tile,
        ),
        child: Stack(clipBehavior: Clip.none, children: children),
      );
}

class _Penyalur extends StatelessWidget {
  const _Penyalur({required this.left, required this.top, required this.width, required this.grow, required this.nama});

  final double left;
  final double top;
  final double width;
  final double grow;
  final String nama;

  @override
  Widget build(BuildContext context) => At(
        left,
        top,
        w: width,
        grow: grow,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Penyalur Pangan', style: AppText.light(12, AppColors.textMuted)),
            Row(
              children: [
                Image.asset(AppAssets.avatarToko, width: 22, height: 22),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(nama,
                      maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.bold(12, AppColors.textSoft)),
                ),
              ],
            ),
          ],
        ),
      );
}

/// Kartu foto kecil + nama pangan di halaman transaksi.
class FoodSummaryCard extends StatelessWidget {
  const FoodSummaryCard({super.key, required this.pangan, this.width = 370});

  final Pangan pangan;
  final double width;

  @override
  Widget build(BuildContext context) => Container(
        width: context.fluid(width),
        height: 101,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(24),
          boxShadow: AppShadows.infoCard,
        ),
        child: Stack(
          children: [
            At(21, 11, child: FoodPhoto(pangan.foto, slot: PhotoSlot.thumb)),
            At(118, 28,
                w: 236,
                grow: 1,
                child: Text(pangan.nama,
                    maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.bold(18, AppColors.black))),
            At(118, 55, child: Text(pangan.kategori, style: AppText.light(12, AppColors.black))),
          ],
        ),
      );
}
