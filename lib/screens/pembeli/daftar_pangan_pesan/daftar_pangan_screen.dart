import 'dart:async';

import 'package:flutter/material.dart';

import '../../../models/dummy_data.dart';
import '../../../models/pangan.dart';
import '../../../themes/app_colors.dart';
import '../../../themes/app_shadows.dart';
import '../../../themes/app_text_styles.dart';
import '../../../utils/extensions.dart';
import '../../../widgets/common/app_button.dart';
import '../../../widgets/common/app_field.dart';
import '../../../widgets/common/at.dart';
import '../../../widgets/common/sempat_page.dart';
import '../../../widgets/food/category_list.dart';
import '../../../widgets/food/food_cards.dart';
import '../minta_bantuan/minta_bantuan_screen.dart';
import 'detail_pangan_screen.dart';
import '../../../models/kategori_pangan.dart';
import '../../../services/session_service.dart';
import '../../../widgets/common/data_view.dart';

/// Tab Pangan pembeli: pencarian, kategori, dan daftar pangan.
class DaftarPanganScreen extends StatefulWidget {
  const DaftarPanganScreen({super.key});

  @override
  State<DaftarPanganScreen> createState() => _DaftarPanganScreenState();
}

class _DaftarPanganScreenState extends State<DaftarPanganScreen> {
  String _query = '';

  int? _kategori;
  Timer? _tunda;

  List<Pangan> _saring(List<Pangan> items) => [
        for (final p in items)
          if ('${p.nama} ${p.kategori} ${p.penyalur}'.toLowerCase().contains(_query.toLowerCase())) p,
      ];

  /// Server baru ditanya setelah pengguna berhenti mengetik.
  void _cari(String kata, Future<void> Function() segarkan) {
    setState(() => _query = kata);
    _tunda?.cancel();
    _tunda = Timer(const Duration(milliseconds: 400), segarkan);
  }

  @override
  void dispose() {
    _tunda?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => DataView<List<Pangan>>(
        contoh: DummyData.daftarPangan,
        muat: (api) => api.cariPangan(
          cari: _query.trim(),
          kategori: _kategori == null ? null : KategoriPangan.values[_kategori!],
        ),
        tiap: const Duration(seconds: 60),
        kerangka: (isi) => Center(child: isi),
        builder: (_, items, segarkan) =>
            _halaman(SessionService.api == null ? _saring(items) : items, segarkan),
      );

  Widget _halaman(List<Pangan> items, Future<void> Function() segarkan) => SempatPage(
        showBack: false,
        headerHeight: 133,
        headerChildren: [
          At(20, 50, child: Text('Pangan', style: AppText.display(32, AppColors.primaryDark))),
          At(20, 93, child: Text('Temukan pangan yang tersedia di sekitarmu', style: AppText.bold(16))),
        ],
        bottomSpace: 180,
        onRefresh: segarkan,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 20),
              child: SearchBox(
                hint: 'Cari Pangan',
                fill: AppColors.surface,
                shadow: AppShadows.soft,
                iconRight: 26,
                onChanged: (v) => _cari(v, segarkan),
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.only(left: 20),
              child: _BantuanBanner(onTap: () => context.push(const MintaBantuanScreen())),
            ),
            const SizedBox(height: 14),
            Padding(
              padding: const EdgeInsets.only(left: 20),
              child: Text('Berdasarkan Kategori', style: AppText.bold(16, AppColors.black)),
            ),
            const SizedBox(height: 12),
            CategoryList(
              selected: _kategori,
              onSelected: SessionService.api == null
                  ? null
                  : (i) {
                      setState(() => _kategori = _kategori == i ? null : i);
                      segarkan();
                    },
            ),
            const SizedBox(height: 24),
            for (final pangan in items)
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 0, 0, 24),
                child: FoodListCard(
                  pangan: pangan,
                  onTap: () async {
                    await context.push<void>(DetailPanganScreen(pangan: pangan));
                    await segarkan();
                  },
                ),
              ),
            if (items.isEmpty)
              SizedBox(
                width: double.infinity,
                child: Text('Pangan tidak ditemukan',
                    textAlign: TextAlign.center, style: AppText.bold(16, AppColors.textMuted)),
              ),
          ],
        ),
      );
}

class _BantuanBanner extends StatelessWidget {
  const _BantuanBanner({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Container(
        width: context.fluid(362),
        height: 120,
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(24),
          boxShadow: AppShadows.floating,
        ),
        child: Stack(
          children: [
            At(0, 13,
                w: 362,
                grow: 1,
                child: Text('Butuh Bantuan Pangan?',
                    textAlign: TextAlign.center, style: AppText.bold(18, Colors.white))),
            At(0, 39,
                w: 362,
                grow: 1,
                child: Text('Dapatkan pangan dari donasi yang tersedia',
                    textAlign: TextAlign.center, style: AppText.book(14, Colors.white))),
            At(112, 67,
                pin: .5,
                child: AppButton.small('Minta Bantuan',
                    width: 137, style: AppButtonStyle.secondary, onTap: onTap)),
          ],
        ),
      );
}
