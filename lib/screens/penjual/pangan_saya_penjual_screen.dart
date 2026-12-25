import 'package:flutter/material.dart';

import '../../models/dummy_data.dart';
import '../../models/pangan.dart';
import '../../themes/app_colors.dart';
import '../../themes/app_shadows.dart';
import '../../themes/app_text_styles.dart';
import '../../utils/extensions.dart';
import '../../widgets/common/sempat_page.dart';
import '../../widgets/common/segment_tabs.dart';
import '../../widgets/food/category_list.dart';
import '../../widgets/food/food_cards.dart';
import 'pangan_saya_donasi/detail_donasi_screen.dart';
import 'pangan_saya_penjualan/detail_penjualan_screen.dart';
import '../../models/kategori_pangan.dart';
import '../../widgets/common/data_view.dart';

/// Halaman detail yang sesuai dengan jenis dan status [p] dari server.
Widget detailPanganPenjual(Pangan p) => p.donasi
    ? DetailDonasiScreen(stage: p.pesananId == null ? DonasiStage.menunggu : DonasiStage.proses, pangan: p)
    : DetailPenjualanScreen(stage: p.pesananId == null ? PenjualanStage.aktif : PenjualanStage.disiapkan, pangan: p);

/// Tab Pangan penjual: riwayat Penjualan dan Donasi.
class PanganSayaPenjualScreen extends StatefulWidget {
  const PanganSayaPenjualScreen({super.key, this.donasi = false, this.filter = 0});

  final bool donasi;
  final int filter;

  @override
  State<PanganSayaPenjualScreen> createState() => _PanganSayaPenjualScreenState();
}

class _PanganSayaPenjualScreenState extends State<PanganSayaPenjualScreen> {
  late bool _donasi = widget.donasi;
  late int _filter = widget.filter;

  List<Pangan> get _items => switch ((_donasi, _filter)) {
        (false, 0) => DummyData.penjualanAktif,
        (false, 1) => DummyData.penjualanProses,
        (false, _) => DummyData.penjualanSelesai,
        (true, 0) => DummyData.donasiAktif,
        (true, _) => DummyData.donasiPenerima,
      };

  StatusPangan get _status => switch (_filter) {
        0 => StatusPangan.aktif,
        1 => StatusPangan.proses,
        _ => _donasi ? StatusPangan.didonasikan : StatusPangan.terjual,
      };

  int? _kategori;

  /// Pangan pada tab, status, dan kategori yang dipilih.
  List<Pangan> _saring(List<Pangan>? semua) => semua == null
      ? _items
      : [
          for (final p in semua)
            if (p.donasi == _donasi &&
                p.status == _status &&
                (_kategori == null || p.kategori == KategoriPangan.values[_kategori!].label))
              p,
        ];

  Future<void> _open(Pangan p, Future<void> Function() segarkan) async {
    if (p.id > 0) {
      await context.push<void>(detailPanganPenjual(p));
      return segarkan();
    }
    await context.push<void>(_donasi
        ? DetailDonasiScreen(stage: [DonasiStage.menunggu, DonasiStage.proses, DonasiStage.selesai][_filter])
        : DetailPenjualanScreen(
            stage: [PenjualanStage.aktif, PenjualanStage.disiapkan, PenjualanStage.terjual][_filter]));
  }

  @override
  Widget build(BuildContext context) => DataView<List<Pangan>?>(
        contoh: null,
        muat: (api) => api.panganSaya(),
        tiap: const Duration(seconds: 30),
        kerangka: (isi) => Center(child: isi),
        builder: (_, semua, segarkan) => _halaman(_saring(semua), segarkan),
      );

  Widget _halaman(List<Pangan> items, Future<void> Function() segarkan) => SempatPage(
        showBack: false,
        headerHeight: 54,
        headerColor: AppColors.statusBar,
        bottomSpace: 125,
        onRefresh: segarkan,
        child: Transform.translate(
          offset: const Offset(0, -54),
          child: Stack(
            children: [
              FolderTabs(
                labels: const ['Penjualan', 'Donasi'],
                index: _donasi ? 1 : 0,
                offsets: _donasi
                    ? const [Offset(29, 80), Offset(217, 70)]
                    : const [Offset(20, 73), Offset(207, 80)],
                onChanged: (i) => setState(() => _donasi = i == 1),
              ),
              Container(
                margin: const EdgeInsets.only(top: 120),
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                  boxShadow: AppShadows.tabBody,
                ),
                child: _content(items, segarkan),
              ),
            ],
          ),
        ),
      );

  Widget _content(List<Pangan> items, Future<void> Function() segarkan) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 15),
          _pad(Text('Pangan Saya', style: AppText.display(24))),
          _pad(Text('Kelola dan lihat riwayat pangan\nyang kamu ${_donasi ? 'donasikan' : 'salurkan'}',
              style: AppText.bold(16, AppColors.textMuted))),
          const SizedBox(height: 11),
          _pad(Text('Filter Berdasarkan', style: AppText.light(12, AppColors.black)), 19),
          const SizedBox(height: 10),
          _pad(
            SegmentTabs(
              labels: const ['Aktif', 'Proses', 'Selesai'],
              index: _filter,
              width: 363,
              itemWidth: 113,
              onChanged: (i) => setState(() => _filter = i),
            ),
            19,
          ),
          const SizedBox(height: 10),
          _pad(Text('Kategori Pangan', style: AppText.bold(18, AppColors.primaryDark))),
          const SizedBox(height: 13),
          CategoryList(
            padding: 22,
            selected: _kategori,
            onSelected: (i) => setState(() => _kategori = _kategori == i ? null : i),
          ),
          const SizedBox(height: 30),
          if (items.isEmpty)
            SizedBox(
              width: double.infinity,
              child: KosongView(pesan: 'Belum ada ${_donasi ? 'donasi' : 'penjualan'} di sini'),
            ),
          Padding(
            padding: const EdgeInsets.only(left: 19),
            child: Wrap(
              spacing: 6,
              runSpacing: 20,
              children: [
                for (final p in items)
                  SellerFoodCard(
                    pangan: p,
                    status: _status,
                    donasi: _donasi,
                    ribbonColor: _filter == 2 ? AppColors.secondary : null,
                    onTap: () => _open(p, segarkan),
                  ),
              ],
            ),
          ),
        ],
      );

  Widget _pad(Widget child, [double left = 22]) => Padding(padding: EdgeInsets.only(left: left), child: child);
}
