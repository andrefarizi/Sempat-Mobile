import 'package:flutter/material.dart';

import '../../../models/pangan.dart';
import '../../../themes/app_colors.dart';
import '../../../utils/app_assets.dart';
import '../../../utils/extensions.dart';
import '../../../widgets/common/app_button.dart';
import '../../../widgets/common/at.dart';
import '../../../widgets/common/sempat_page.dart';
import '../../../widgets/food/badges.dart';
import '../../../widgets/food/food_hero.dart';
import '../../../widgets/order/contact_card.dart';
import '../../../widgets/order/detail_section.dart';
import '../../../widgets/order/info_card.dart';
import 'detail_transaksi_screen.dart';

/// Detail pangan yang akan dibeli.
class DetailPanganScreen extends StatelessWidget {
  const DetailPanganScreen({super.key, required this.pangan});

  final Pangan pangan;

  @override
  Widget build(BuildContext context) => SempatPage(
        title: 'Detail Pangan',
        bottomSpace: 79,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FoodHero(
                foto: pangan.foto,
                kategori: pangan.kategori,
                nama: pangan.nama,
                badge: At(258, 12,
                    pin: 1,
                    child: DistanceBadge(pangan.jarak.isEmpty ? '1.5' : pangan.jarak, rounded: true)),
              ),
              const SizedBox(height: 18),
              DetailSection(
                title: 'Informasi Pangan',
                color: AppColors.black,
                gap: 10,
                child: InfoCard(
                  height: 233,
                  rows: [
                    InfoRow('Harga Pangan', pangan.harga),
                    InfoRow('Berat', pangan.beratLengkap, gap: 38),
                    const InfoRow.layak(),
                    InfoRow('Masa Tahan', pangan.masaTahan),
                    InfoRow('Di Publikasikan', pangan.terbit),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              DetailSection(
                title: 'Penyalur Pangan',
                child: SectionCard(
                  height: 76,
                  children: [
                    PersonTile(
                      top: 8,
                      textDy: 7,
                      avatar: AppAssets.avatarToko,
                      label: 'Nama Penyalur',
                      name: pangan.penyalur.isEmpty || pangan.penyalur == 'Zahran Backery'
                          ? 'Zahran Bakery'
                          : pangan.penyalur,
                      nameWidth: 280,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 29),
              AppButton('Beli Pangan', onTap: () => context.push(DetailTransaksiScreen(pangan: pangan))),
            ],
          ),
        ),
      );
}
