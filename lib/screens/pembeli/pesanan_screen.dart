import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../models/dummy_data.dart';
import '../../models/pangan.dart';
import '../../services/session_service.dart';
import '../../themes/app_colors.dart';
import '../../themes/app_text_styles.dart';
import '../../utils/app_assets.dart';
import '../../utils/extensions.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/at.dart';
import '../../widgets/common/segment_tabs.dart';
import '../../widgets/common/sempat_icon.dart';
import '../../widgets/common/sempat_page.dart';
import '../../widgets/food/category_list.dart';
import '../../widgets/food/food_cards.dart';
import '../../widgets/popup/app_popup.dart';
import 'donasi_saya/detail_bantuan_screen.dart';
import 'minta_bantuan/minta_bantuan_screen.dart';
import 'pembelian_saya/detail_pembelian_screen.dart';
import 'pesanan_detail_view.dart';
import '../../models/bantuan.dart';
import '../../models/kategori_pangan.dart';
import '../../models/pesanan.dart';
import '../../widgets/common/data_view.dart';
import '../../services/sempat_api.dart';

typedef _Isi = ({List<Pesanan> pembelian, List<Pesanan> bantuan, PengajuanBantuan pengajuan});

/// Tab Pesanan pembeli: Pembelian dan Bantuan, masing-masing Proses / Selesai.
class PesananScreen extends StatefulWidget {
  const PesananScreen({super.key, this.bantuan = false, this.selesai = false});

  final bool bantuan;
  final bool selesai;

  @override
  State<PesananScreen> createState() => _PesananScreenState();
}

class _PesananScreenState extends State<PesananScreen> {
  late bool _bantuan = widget.bantuan;
  late bool _selesai = widget.selesai;

  /// Kartu pangan beserta jarak antarbaris.
  static const _tinggiBaris = 292.0;

  int? _kategori;

  /// Data dari server; null pada mode contoh.
  _Isi? _isi;
  Future<void> Function() _segarkan = () async {};

  Future<void> _cariBantuan() async {
    if (SessionService.api != null) {
      await _segarkan();
      if (!mounted) return;
      if (_isi!.pengajuan.status == StatusBantuan.ditemukan) {
        await showSempatPopup<bool>(context, const StatusPopup(title: 'Bantuan ditemukan!'));
      } else {
        beriPesan(context, _isi!.pengajuan.keterangan ?? 'Belum ada bantuan yang sesuai');
      }
      return;
    }
    await showStatusUpdate(
      context,
      loading: const SearchingPopup(
        title: 'Memperbarui Status Bantuan',
        message: 'Mencari bantuan yang sesuai untuk kamu',
      ),
      result: const StatusPopup(title: 'Bantuan ditemukan!'),
      aksi: (_) async {},
    );
    if (mounted) setState(() => SessionService.bantuan = StatusBantuan.ditemukan);
  }

  void _open(Pangan pangan) {
    final stage = _selesai
        ? PesananStage.selesai
        : pangan.status == StatusPangan.pengantaran
            ? PesananStage.perjalanan
            : PesananStage.disiapkan;
    context.push(_bantuan ? DetailBantuanScreen(stage: stage) : DetailPembelianScreen(stage: stage));
  }

  Future<void> _openPesanan(Pesanan p) async {
    final stage = tahapDari(p);
    await context.push<void>(p.bantuan
        ? DetailBantuanScreen(stage: stage, pesanan: p)
        : DetailPembelianScreen(stage: stage, pesanan: p));
    await _segarkan();
  }

  /// Kartu pada tab, status, dan kategori yang dipilih, beserta aksi saat ditekan.
  List<(Pangan, StatusPangan?, VoidCallback)> get _kartu {
    final isi = _isi;
    if (isi == null) {
      return [
        for (final p in !_bantuan && !_selesai ? DummyData.pembelianProses : DummyData.pembelianProses.take(1))
          (p, _selesai ? StatusPangan.selesai : p.status, () => _open(p)),
      ];
    }
    return [
      for (final p in _bantuan ? isi.bantuan : isi.pembelian)
        if (p.berjalan != _selesai &&
            (_kategori == null || p.pangan.kategori == KategoriPangan.values[_kategori!].label))
          (p.pangan, p.label, () => _openPesanan(p)),
    ];
  }

  @override
  Widget build(BuildContext context) => DataView<_Isi?>(
        contoh: null,
        muat: (api) async {
          final ((pembelian, bantuan), pengajuan) = await sekaligus(
            sekaligus(api.pesananSaya(bantuan: false), api.pesananSaya(bantuan: true)),
            api.bantuan(),
          );
          return (pembelian: pembelian, bantuan: bantuan, pengajuan: pengajuan);
        },
        tiap: const Duration(seconds: 15),
        kerangka: (isi) => Center(child: isi),
        builder: (_, isi, segarkan) {
          _isi = isi;
          _segarkan = segarkan;
          return _halaman();
        },
      );

  Widget _halaman() {
    final kartu = _kartu;
    // Baris filter bergeser mengikuti panjang subjudul di desain.
    final filterTop = !_bantuan ? 210.0 : (_selesai ? 219.0 : 226.0);
    return SempatPage(
      showBack: false,
      headerHeight: 54,
      headerColor: AppColors.statusBar,
      bottomSpace: 0,
      onRefresh: _isi == null ? null : _segarkan,
      child: Transform.translate(
        offset: const Offset(0, -54),
        child: SizedBox(
          height: math.max(930, 522 + (kartu.length / 2).ceil() * _tinggiBaris + 110),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              FolderTabs(
                labels: const ['Pembelian', 'Bantuan'],
                index: _bantuan ? 1 : 0,
                offsets: _bantuan
                    ? const [Offset(20, 78), Offset(207, 72)]
                    : const [Offset(20, 73), Offset(207, 80)],
                onChanged: (i) => setState(() => _bantuan = i == 1),
              ),
              At(22, 135,
                  child: Text(_bantuan ? 'Bantuan Pangan' : 'Pembelian Saya', style: AppText.display(24))),
              At(22, 171,
                  child: Text(
                      _bantuan
                          ? 'Lihat pangan bantuan yang sedang dan\ntelah diterima'
                          : 'Kelola dan lihat riwayat pesanan',
                      style: AppText.bold(16, AppColors.textMuted))),
              At(22, filterTop, child: Text('Filter Berdasarkan', style: AppText.light(12, AppColors.black))),
              At(22, filterTop + 28,
                  child: SegmentTabs(
                    labels: const ['Proses', 'Selesai'],
                    index: _selesai ? 1 : 0,
                    width: 368,
                    itemWidth: 178,
                    activeColor: AppColors.primaryLight,
                    activeRadius: BorderRadius.circular(6),
                    onChanged: (i) => setState(() => _selesai = i == 1),
                  )),
              At(22, 290, child: Text('Kategori Pangan', style: AppText.bold(18, AppColors.primaryDark))),
              At(0, 330,
                  w: 402,
                  grow: 1,
                  child: CategoryList(
                    padding: 22,
                    selected: _kategori,
                    onSelected: _isi == null ? null : (i) => setState(() => _kategori = _kategori == i ? null : i),
                  )),
              ..._list(kartu),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _list(List<(Pangan, StatusPangan?, VoidCallback)> kartu) {
    final keterangan = _isi?.pengajuan.keterangan;
    if (_bantuan && !_selesai && (_isi == null || !_isi!.bantuan.any((p) => p.berjalan))) {
      switch (_isi?.pengajuan.status ?? SessionService.bantuan) {
        case StatusBantuan.belumAda:
          return _empty(
            const At(124, 515, pin: .5, child: SempatIcon(AppIcons.order, size: 156, color: AppColors.filterLine)),
            671,
            'Belum ada Pengajuan\nBantuan',
            749,
            'Ajukan Bantuan',
            () => context.push(const MintaBantuanScreen()),
            keterangan,
          );
        case StatusBantuan.diajukan:
          return _empty(
            const At(115, 515, pin: .5, child: SempatIcon(AppIcons.emptyBox, size: 173, color: AppColors.filterLine)),
            688,
            'Belum ada Bantuan Diterima',
            736,
            'Perbarui Status',
            _cariBantuan,
            keterangan,
          );
        case StatusBantuan.ditemukan:
          break;
      }
    }
    return [
      At(17, 482,
          child: Text(_bantuan ? 'Daftar Bantuan' : 'Daftar Pesanan', style: AppText.bold(20, AppColors.black))),
      if (kartu.isEmpty)
        At(20, 540,
            w: 362,
            grow: 1,
            child: KosongView(pesan: _bantuan ? 'Belum ada bantuan di sini' : 'Belum ada pesanan di sini')),
      for (final (i, (pangan, status, buka)) in kartu.indexed)
        At(17 + 194.0 * (i % 2), 522 + _tinggiBaris * (i ~/ 2),
            pin: .5 * (i % 2),
            child: BuyerFoodCard(
              pangan: pangan,
              grow: .5,
              status: status,
              onTap: buka,
            )),
    ];
  }

  List<Widget> _empty(
          Widget icon, double textTop, String text, double buttonTop, String button, VoidCallback onTap,
          String? keterangan) =>
      [
        icon,
        At(20, textTop,
            w: 363,
            grow: 1,
            child:
                Text(text, textAlign: TextAlign.center, style: AppText.bold(20, AppColors.textMuted))),
        At(127, buttonTop, pin: .5, child: AppButton.small(button, width: 150, onTap: onTap)),
        if (keterangan != null)
          At(20, buttonTop + 52,
              w: 363,
              grow: 1,
              child: Text(keterangan, textAlign: TextAlign.center, style: AppText.light(12, AppColors.textMuted))),
      ];
}
