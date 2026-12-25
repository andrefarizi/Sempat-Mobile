import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../models/dummy_data.dart';
import '../../../themes/app_colors.dart';
import '../../../themes/app_shadows.dart';
import '../../../themes/app_text_styles.dart';
import '../../../utils/app_assets.dart';
import '../../../utils/extensions.dart';
import '../../../widgets/common/app_button.dart';
import '../../../widgets/common/at.dart';
import '../../../widgets/common/notification_button.dart';
import '../../../widgets/common/sempat_icon.dart';
import '../../../widgets/common/sempat_page.dart';
import '../../../widgets/food/food_cards.dart';
import '../../../widgets/order/location_card.dart';
import '../daftar_pangan_pesan/detail_pangan_screen.dart';
import '../minta_bantuan/minta_bantuan_screen.dart';
import 'notifikasi_pembeli_screen.dart';
import 'pilih_lokasi_screen.dart';
import '../../../models/pangan.dart';
import '../../../services/session_service.dart';
import '../../../widgets/common/data_view.dart';
import '../../../services/sempat_api.dart';

typedef _Isi = ({List<Pangan> terdekat, List<Pangan> rekomendasi});

/// Beranda pembeli: lokasi, pangan terdekat, bantuan, dan rekomendasi.
class BerandaPembeliScreen extends StatelessWidget {
  const BerandaPembeliScreen({super.key, required this.onSeeAll});

  final VoidCallback onSeeAll;

  // Koordinat memakai titik nol di bawah status bar (54).
  static const _top = 54.0;

  @override
  Widget build(BuildContext context) => DataView<_Isi>(
        contoh: const (terdekat: DummyData.panganTerdekat, rekomendasi: DummyData.rekomendasi),
        muat: (api) async {
          final (terdekat, terbaru) =
              await sekaligus(api.cariPangan(jumlah: 10), api.cariPangan(terbaru: true, jumlah: 5));
          return (terdekat: terdekat, rekomendasi: terbaru);
        },
        tiap: const Duration(seconds: 60),
        kerangka: (isi) => Center(child: isi),
        builder: _halaman,
      );

  Widget _halaman(BuildContext context, _Isi data, Future<void> Function() segarkan) {
    Future<void> buka(Widget halaman) async {
      await context.push<void>(halaman);
      await segarkan();
    }

    return SempatPage(
        showBack: false,
        headerHeight: _top,
        headerColor: AppColors.statusBar,
        bottomSpace: 110,
        onRefresh: segarkan,
        child: SizedBox(
          height: 1444 - _top + 152 * (math.max(1, data.rekomendasi.length) - 3),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              At(20, 72 - _top, w: 82, h: 20, child: Image.asset(AppAssets.logoHorizontal)),
              At(338, 60 - _top, pin: 1, child: NotificationButton(onTap: () => buka(const NotifikasiPembeliScreen()))),
              const At(20, 120 - _top, child: _Hero()),
              At(38, 341 - _top,
                  child: LocationCard(
                    width: 322,
                    height: 57,
                    pinOffset: const Offset(23, 9),
                    textTop: 14,
                    trailing: const At(287, 20,
                        pin: 1,
                        child: SempatIcon(AppIcons.chevron, size: 22, color: AppColors.primaryDark)),
                    onTap: () => buka(const PilihLokasiScreen()),
                  )),
              At(20, 420 - _top, child: Text('Pangan Terdekat', style: AppText.bold(20, AppColors.black))),
              At(0, 460 - _top,
                  w: 402,
                  grow: 1,
                  h: 280,
                  child: data.terdekat.isEmpty
                      ? const KosongView(pesan: 'Belum ada pangan di sekitarmu. Coba lagi nanti ya.')
                      : ListView.separated(
                    scrollDirection: Axis.horizontal,
                    clipBehavior: Clip.none,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: data.terdekat.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 12),
                    itemBuilder: (_, i) {
                      final pangan = data.terdekat[i];
                      return BuyerFoodCard(
                          pangan: pangan, onTap: () => buka(DetailPanganScreen(pangan: pangan)));
                    },
                  )),
              At(20, 767 - _top, child: _BantuanCard(onTap: () => context.push(const MintaBantuanScreen()))),
              At(20, 956 - _top, child: Text('Rekomendasi Pangan', style: AppText.bold(20, AppColors.black))),
              Positioned(
                right: 15,
                top: 959 - _top,
                child: GestureDetector(
                  onTap: onSeeAll,
                  child: Text('Lihat Semua',
                      style: AppText.bold(16, AppColors.primaryDark)
                          .copyWith(decoration: TextDecoration.underline)),
                ),
              ),
              for (final (i, pangan) in data.rekomendasi.indexed)
                At(20, 1000 - _top + 152 * i,
                    child: FoodRecommendationCard(
                      pangan: pangan,
                      onTap: () => buka(DetailPanganScreen(pangan: pangan)),
                    )),
              if (data.rekomendasi.isEmpty)
                At(20, 1000 - _top,
                    w: 362, grow: 1, child: const KosongView(pesan: 'Belum ada pangan yang tersedia')),
            ],
          ),
        ),
      );
  }
}

class _Hero extends StatelessWidget {
  const _Hero();

  @override
  Widget build(BuildContext context) => Container(
        width: context.fluid(360),
        height: 240,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(gradient: AppColors.headerGradient, borderRadius: BorderRadius.circular(24)),
        child: Stack(
          children: [
            At(8, 43, w: 245, h: 196, child: Image.asset(AppAssets.homePembeli)),
            Positioned(
              right: 30,
              top: 55,
              child: Text('Halo', style: AppText.bold(20, AppColors.background)),
            ),
            Positioned(
              right: 31,
              top: 74,
              width: context.fluid(160),
              child: Text(SessionService.pengguna?.nama ?? 'Pengguna',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right,
                  style: AppText.display(24, AppColors.background)),
            ),
            Positioned(
              right: 30,
              top: 106,
              child: Text('Mau cari pangan apa\nhari ini?',
                  textAlign: TextAlign.right, style: AppText.bold(16, AppColors.background)),
            ),
          ],
        ),
      );
}

class _BantuanCard extends StatelessWidget {
  const _BantuanCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Container(
        width: context.fluid(367),
        height: 164,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(24),
          boxShadow: AppShadows.wide,
        ),
        foregroundDecoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.primary, width: 2),
        ),
        child: Stack(
          children: [
            At(12, 26, child: Text('Butuh Bantuan Pangan?', style: AppText.bold(18, AppColors.primaryDark))),
            At(12, 54, child: Text('Ajukan bantuan dan dapatkan\npangan yang tersedia', style: AppText.light(12))),
            At(12, 98, child: AppButton.small('Minta Bantuan', width: 151, onTap: onTap)),
            At(225, 40, w: 118, h: 81, pin: 1, child: Image.asset(AppAssets.mintaBantuan)),
          ],
        ),
      );
}
