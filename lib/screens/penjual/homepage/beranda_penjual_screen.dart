import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../models/dummy_data.dart';
import '../../../models/pangan.dart';
import '../../../themes/app_colors.dart';
import '../../../themes/app_shadows.dart';
import '../../../themes/app_text_styles.dart';
import '../../../themes/app_theme.dart';
import '../../../utils/app_assets.dart';
import '../../../utils/extensions.dart';
import '../../../widgets/common/app_button.dart';
import '../../../widgets/common/at.dart';
import '../../../widgets/common/notification_button.dart';
import '../../../widgets/common/sempat_icon.dart';
import '../../../widgets/food/badges.dart';
import '../../../widgets/food/food_photo.dart';
import '../form_pangan_screen.dart';
import 'notifikasi_penjual_screen.dart';
import '../../../services/session_service.dart';
import '../../../widgets/common/data_view.dart';
import '../pangan_saya_penjual_screen.dart';
import '../../../services/sempat_api.dart';

typedef _Ringkasan = ({int terjual, int didonasikan, List<Pangan> aktivitas});

/// Beranda penjual: ringkasan dampak, cek AI, opsi utama, dan aktivitas.
class BerandaPenjualScreen extends StatelessWidget {
  const BerandaPenjualScreen({super.key, required this.onSeeAll});

  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) => DataView<_Ringkasan>(
        contoh: const (terjual: 24000, didonasikan: 8000, aktivitas: DummyData.aktivitasTerakhir),
        muat: (api) async {
          final (dampak, pangan) = await sekaligus(api.dampakHariIni(), api.panganSaya());
          return (terjual: dampak.terjual, didonasikan: dampak.didonasikan, aktivitas: pangan.take(10).toList());
        },
        tiap: const Duration(seconds: 30),
        kerangka: (isi) => Center(child: isi),
        builder: _isi,
      );

  Widget _isi(BuildContext context, _Ringkasan data, Future<void> Function() segarkan) {
    final shift = context.topShift;
    Future<void> openForm(bool donasi) => context.push<void>(FormPanganScreen(donasi: donasi));
    Future<void> open(Pangan p) async {
      // Aktivitas contoh tidak punya halaman detail di desain.
      if (p.id == 0) return;
      await context.push<void>(detailPanganPenjual(p));
      await segarkan();
    }

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.overlayLight,
      child: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: segarkan,
        child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: SizedBox(
          height: 1220 + shift + context.bottomExtra,
          child: Stack(
            children: [
              At(0, 0,
                  w: 402,
                  grow: 1,
                  h: 329 + shift,
                  child: const DecoratedBox(decoration: BoxDecoration(gradient: AppColors.headerGradient))),
              Positioned.fill(
                top: shift,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    At(215, 115, pin: .8, w: 160, h: 324, child: Image.asset(AppAssets.homePenjual)),
                    const Positioned(
                      left: 0,
                      right: 0,
                      top: 298,
                      bottom: 0,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                        ),
                      ),
                    ),
                    At(20, 60, w: 24, h: 20, child: Image.asset(AppAssets.logoInverse)),
                    At(47, 58, child: Text('SemPat', style: AppText.display(16, AppColors.primaryLight))),
                    At(338, 60, pin: 1, child: NotificationButton(onTap: () => context.push(const NotifikasiPenjualScreen()))),
                    At(48, 139, child: Text('Halo ,', style: AppText.bold(20, AppColors.background))),
                    At(47, 158,
                        w: 175,
                        child: Text(SessionService.pengguna?.nama ?? 'Pengguna',
                            maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.display(24, AppColors.background))),
                    At(48, 192,
                        w: 170,
                        child: Text('Yuk, kelola pangan\nsurplusmu hari ini.',
                            style: AppText.bold(16, AppColors.background))),
                    At(20, 275, child: _DampakCard(terjual: data.terjual, didonasikan: data.didonasikan)),
                    At(21, 420, child: _CekAiCard(onTap: () => openForm(false))),
                    At(21, 604, child: Text('Opsi Utama', style: AppText.bold(20, AppColors.black))),
                    At(21, 646,
                        child: _OptionCard(
                          label: 'Jual Pangan',
                          color: AppColors.primary,
                          image: AppAssets.jualPangan,
                          imageRect: const Rect.fromLTWH(46, 43, 117, 121),
                          labelLeft: 14,
                          onTap: () => openForm(false),
                        )),
                    At(208, 646,
                        pin: .5,
                        child: _OptionCard(
                          label: 'Donasi Pangan',
                          color: AppColors.secondary,
                          image: AppAssets.donasiPangan,
                          imageRect: const Rect.fromLTWH(11, 56, 114, 108),
                          labelRight: 12,
                          onTap: () => openForm(true),
                        )),
                    At(21, 836, child: Text('Aktivitas Terakhir', style: AppText.bold(20, AppColors.black))),
                    Positioned(
                      right: 20,
                      top: 839,
                      child: GestureDetector(
                        onTap: onSeeAll,
                        child: Text(
                          'Lihat Semua',
                          style: AppText.bold(16, AppColors.primaryDark)
                              .copyWith(decoration: TextDecoration.underline),
                        ),
                      ),
                    ),
                    At(0, 878,
                        w: 402,
                  grow: 1,
                        h: 207,
                        child: data.aktivitas.isEmpty
                            ? const KosongView(pesan: 'Belum ada aktivitas. Yuk, mulai jual atau donasikan panganmu.')
                            : ListView.separated(
                          scrollDirection: Axis.horizontal,
                          clipBehavior: Clip.none,
                          padding: const EdgeInsets.only(left: 21, right: 9),
                          itemCount: data.aktivitas.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 8),
                          itemBuilder: (_, i) => GestureDetector(
                            onTap: () => open(data.aktivitas[i]),
                            child: _ActivityCard(pangan: data.aktivitas[i]),
                          ),
                        )),
                  ],
                ),
              ),
            ],
          ),
        ),
        ),
      ),
    );
  }
}

class _DampakCard extends StatelessWidget {
  const _DampakCard({required this.terjual, required this.didonasikan});

  /// Dalam gram.
  final int terjual;
  final int didonasikan;

  @override
  Widget build(BuildContext context) => Container(
        width: context.fluid(362),
        height: 119,
        decoration: BoxDecoration(
          color: AppColors.primaryLight,
          borderRadius: BorderRadius.circular(12),
          boxShadow: AppShadows.floating,
        ),
        child: Stack(
          children: [
            At(22, 16, child: Text('Dampakmu Hari Ini', style: AppText.bold(13.44, AppColors.textSoft))),
            At(22, 40, child: _box(context, AppIcons.moneyBag, 28, 19, teksKilogram(terjual), 'Pangan Terjual', 53)),
            At(184, 39, pin: .5, child: _box(context, AppIcons.donation, 24, 21, teksKilogram(didonasikan), 'Terdonasikan', 51)),
          ],
        ),
      );

  Widget _box(BuildContext context, String icon, double size, double iconLeft, String value, String label, double textLeft) => Container(
        width: context.fluid(153, .5),
        height: 62,
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(6),
          boxShadow: AppShadows.soft,
        ),
        child: Stack(
          children: [
            At(iconLeft, 18, child: SempatIcon(icon, size: size, color: AppColors.primary)),
            At(textLeft, 6,
                child: Text.rich(TextSpan(children: [
                  TextSpan(text: value, style: AppText.display(24, AppColors.primaryDark)),
                  TextSpan(text: ' kg', style: AppText.bold(18, AppColors.primaryDark)),
                ]))),
            At(textLeft, 38, child: Text(label, style: AppText.light(12))),
          ],
        ),
      );
}

class _CekAiCard extends StatelessWidget {
  const _CekAiCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Container(
        width: context.fluid(361),
        height: 164,
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(12),
          boxShadow: AppShadows.small,
        ),
        child: Stack(
          children: [
            At(9, 27, child: Text('Cek pangan dengan AI', style: AppText.bold(18, AppColors.primaryDark))),
            At(9, 55,
                w: 200,
                child: Text('Foto panganmu dan dapatkan\nrekomendasi dalam hitungan detik', style: AppText.light(12))),
            At(9, 99, child: AppButton.small('Coba Sekarang', width: 151, onTap: onTap)),
            At(224, 41, w: 121, h: 111, pin: 1, child: Image.asset(AppAssets.cekAi)),
          ],
        ),
      );
}

class _OptionCard extends StatelessWidget {
  const _OptionCard({
    required this.label,
    required this.color,
    required this.image,
    required this.imageRect,
    required this.onTap,
    this.labelLeft,
    this.labelRight,
  });

  final String label;
  final Color color;
  final String image;
  final Rect imageRect;
  final double? labelLeft;
  final double? labelRight;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          width: context.fluid(173, .5),
          height: 170,
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(24)),
          child: Stack(
            children: [
              Positioned.fromRect(rect: imageRect.translate(context.extraWidth / 4, 0), child: Image.asset(image)),
              Positioned(
                left: labelLeft,
                right: labelRight,
                top: 9.5,
                child: Text(label, style: AppText.bold(18, Colors.white)),
              ),
            ],
          ),
        ),
      );
}

class _ActivityCard extends StatelessWidget {
  const _ActivityCard({required this.pangan});

  final Pangan pangan;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: 166,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            At(
              0,
              8,
              w: 155,
              h: 199,
              child: Container(
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: AppShadows.soft,
                ),
                foregroundDecoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.primary),
                ),
                child: Stack(
                  children: [
                    FoodPhoto(pangan.foto, slot: PhotoSlot.activity, radius: 0),
                    At(10, 106, child: Text(pangan.kategori, style: AppText.light(12, AppColors.textMuted))),
                    At(10, 121,
                        w: 138, child: Text(pangan.nama, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.bold(18, AppColors.textStrong))),
                    At(12, 164, child: Text('Berat', style: AppText.book(14, AppColors.textMuted))),
                    Positioned(
                      right: 15,
                      top: 159,
                      child: Text(pangan.berat, style: AppText.bold(20, AppColors.primary)),
                    ),
                  ],
                ),
              ),
            ),
            At(54, 0, child: StatusRibbon.of(
                    pangan.id > 0 && !pangan.donasi && pangan.status == StatusPangan.aktif
                        ? StatusPangan.dijual
                        : pangan.status!)),
          ],
        ),
      );
}
