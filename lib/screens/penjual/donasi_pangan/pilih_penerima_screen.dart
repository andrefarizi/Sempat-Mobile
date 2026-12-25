import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../themes/app_colors.dart';
import '../../../themes/app_shadows.dart';
import '../../../themes/app_text_styles.dart';
import '../../../utils/extensions.dart';
import '../../../widgets/common/app_button.dart';
import '../../../widgets/common/at.dart';
import '../../../widgets/common/sempat_page.dart';
import '../../../widgets/food/badges.dart';
import '../penjual_main_screen.dart';
import '../penjual_popups.dart';
import '../../../models/bantuan.dart';
import '../../../models/dummy_data.dart';
import '../../../models/pangan.dart';
import '../../../widgets/common/data_view.dart';
import '../../../widgets/popup/app_popup.dart';

/// Rekomendasi penerima donasi yang cocok dengan pangan penjual.
class PilihPenerimaScreen extends StatefulWidget {
  const PilihPenerimaScreen({super.key, this.pangan = DummyData.rotiEnak});

  /// Donasi yang sedang dicarikan penerima.
  final Pangan pangan;

  @override
  State<PilihPenerimaScreen> createState() => _PilihPenerimaScreenState();
}

class _PilihPenerimaScreenState extends State<PilihPenerimaScreen> {
  bool _terdekat = true;

  Future<void> _donasikan(Penerima penerima) async {
    final berhasil = await kirimAksi(
      context,
      loading: const LoadingPopup(title: 'Menyalurkan Donasi...'),
      wait: Duration.zero,
      aksi: (api) => api.salurkan(widget.pangan.id, penerima.id),
    );
    if (!berhasil || !mounted) return;
    final detail = await PenjualPopups.confirm(context, PenjualPopups.donasiDisalurkan);
    if (mounted) await context.resetTo(PenjualMainScreen(initialIndex: 1, donasiTab: true, filter: detail ? 1 : 0));
  }

  Future<void> _keluar() async {
    final pilih = await PenjualPopups.confirm(context, PenjualPopups.keluarPenerima);
    if (!pilih && mounted) await context.resetTo(const PenjualMainScreen(initialIndex: 1, donasiTab: true));
  }

  Widget _halaman(Widget isi, [Future<void> Function()? segarkan]) => SempatPage(
        title: 'Pilih Penerima',
        onBack: _keluar,
        bottomSpace: 110,
        onRefresh: segarkan,
        child: isi,
      );

  @override
  Widget build(BuildContext context) => DataView<List<Penerima>>(
        contoh: DummyData.calonPenerima,
        muat: (api) => api.calonPenerima(widget.pangan.id, terdekat: _terdekat),
        kerangka: _halaman,
        builder: (context, penerima, segarkan) {
          final baris = (penerima.length / 2).ceil();
          return _halaman(
            SizedBox(
              height: 258 + math.max(1, baris) * 281 - 5,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  At(20, 14, child: Text('Pilih Penerima Donasi', style: AppText.display(24, AppColors.primaryDark))),
                  At(20, 50,
                      child: Text('Berikut beberapa penerima yang sesuai dengan\npanganmu', style: AppText.book(14))),
                  At(19, 105,
                      child: Text('${penerima.length} penerima ditemukan', style: AppText.bold(16, AppColors.black))),
                  At(19, 129, child: Text('Filter Berdasarkan', style: AppText.light(12, AppColors.black))),
                  At(20, 160,
                      child: _FilterBox(
                        terdekat: _terdekat,
                        onChanged: (v) {
                          setState(() => _terdekat = v);
                          segarkan();
                        },
                      )),
                  if (penerima.isEmpty)
                    At(20, 270,
                        w: 362,
                        grow: 1,
                        child: const KosongView(
                          pesan: 'Belum ada penerima yang menunggu.\n'
                              'Donasimu tetap tersimpan di Pangan Saya, coba lagi nanti.',
                        )),
                  for (final (i, p) in penerima.indexed)
                    At(i.isEven ? 20 : 207, 258.0 + i ~/ 2 * 281,
                        pin: i.isEven ? 0 : .5, child: _PenerimaCard(penerima: p, onTap: () => _donasikan(p))),
                ],
              ),
            ),
            segarkan,
          );
        },
      );
}

class _FilterBox extends StatelessWidget {
  const _FilterBox({required this.terdekat, required this.onChanged});

  final bool terdekat;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Container(
        width: context.fluid(369),
        height: 83,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(12),
          boxShadow: AppShadows.filter,
        ),
        child: Column(
          children: [
            _row('Terdekat', terdekat, () => onChanged(true), 42),
            _row('Paling Membutuhkan', !terdekat, () => onChanged(false), 41),
          ],
        ),
      );

  Widget _row(String label, bool selected, VoidCallback onTap, double height) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          height: height,
          color: selected ? AppColors.primary : AppColors.background,
          padding: const EdgeInsets.only(left: 10),
          child: Row(
            children: [
              Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected ? AppColors.secondary : AppColors.background,
                  border: Border.all(color: selected ? AppColors.primaryLight : AppColors.primary),
                ),
              ),
              const SizedBox(width: 10),
              Text(label, style: AppText.book(14, selected ? AppColors.background : AppColors.text)),
            ],
          ),
        ),
      );
}

class _PenerimaCard extends StatelessWidget {
  const _PenerimaCard({required this.penerima, required this.onTap});

  final Penerima penerima;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: context.fluid(180, .5),
        height: 270,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            At(0, 9,
                w: 175,
                grow: .5,
                h: 260,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.primary),
                    boxShadow: AppShadows.recipient,
                  ),
                )),
            // Blok teks rata bawah terhadap baris kecocokan.
            Positioned(
              left: 12,
              bottom: 82,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(penerima.jenis, style: AppText.light(12, AppColors.black)),
                  SizedBox(
                    width: context.fluid(150, .5),
                    child: Text(penerima.nama,
                        maxLines: 2, overflow: TextOverflow.ellipsis, style: AppText.bold(18, AppColors.black)),
                  ),
                  SizedBox(height: penerima.nama.length > 12 ? 5 : 15),
                  Text('Kebutuhan', style: AppText.light(12, AppColors.black)),
                  Text(penerima.kebutuhan, style: AppText.bold(14, AppColors.primary)),
                  const SizedBox(height: 15),
                  Text('Kecocokan\nPanganmu', style: AppText.light(12, AppColors.black)),
                ],
              ),
            ),
            Positioned(
              left: context.fluid(80, .5),
              bottom: 82,
              width: 86,
              child: Text('${penerima.cocok}%',
                  textAlign: TextAlign.right, style: AppText.display(24, AppColors.secondary)),
            ),
            At(36, 209, pin: .25, child: AppButton.small('Donasikan', width: 124, onTap: onTap)),
            At(87, 0, pin: .5, child: DistanceBadge(penerima.jarak)),
          ],
        ),
      );
}
