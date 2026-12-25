import 'package:flutter/material.dart';

import '../../../models/pangan.dart';
import '../../../themes/app_colors.dart';
import '../../../themes/app_shadows.dart';
import '../../../themes/app_text_styles.dart';
import '../../../utils/app_assets.dart';
import '../../../utils/extensions.dart';
import '../../../widgets/common/app_button.dart';
import '../../../widgets/common/at.dart';
import '../../../widgets/common/select_box.dart';
import '../../../widgets/common/sempat_icon.dart';
import '../../../widgets/common/sempat_page.dart';
import '../../../widgets/food/food_cards.dart';
import '../../../widgets/order/info_card.dart';
import '../../../widgets/order/location_card.dart';
import '../../../widgets/popup/app_popup.dart';
import '../homepage_chatbot/pilih_lokasi_screen.dart';
import '../pembeli_main_screen.dart';
import '../pembeli_popups.dart';
import 'detail_pesanan_popup.dart';
import 'opsi_pengiriman.dart';
import '../../../models/pesanan.dart';
import '../../../widgets/common/data_view.dart';

/// Checkout: lokasi, pengiriman, rincian, dan metode pembayaran.
class DetailTransaksiScreen extends StatefulWidget {
  const DetailTransaksiScreen({super.key, required this.pangan});

  final Pangan pangan;

  @override
  State<DetailTransaksiScreen> createState() => _DetailTransaksiScreenState();
}

class _DetailTransaksiScreenState extends State<DetailTransaksiScreen> {
  /// Sama dengan ONGKIR di backend; server menolak total yang berbeda.
  static const _ongkir = 9000;

  bool? _antar;
  int? _kurir;
  int? _pembayaran;

  // Sebelum pengiriman dipilih, total memakai estimasi biaya antar.
  int get _total => widget.pangan.hargaAngka + (_antar == false ? 0 : _ongkir);

  Future<void> _order() async {
    final antar = _antar, kurir = _kurir, pembayaran = _pembayaran;
    if (antar == null) return beriPesan(context, 'Pilih opsi pengiriman');
    if (antar && kurir == null) return beriPesan(context, 'Pilih kurir pengantaran');
    if (pembayaran == null) return beriPesan(context, 'Pilih metode pembayaran');
    final namaKurir = antar ? OpsiPengiriman.kurir[kurir!].$2 : null;
    final lanjut = await showSempatPopup<bool>(
      context,
      DetailPesananPopup(
        pangan: widget.pangan,
        kurir: namaKurir,
        ongkir: antar ? _ongkir : 0,
      ),
    );
    if (!(lanjut ?? false) || !mounted) return;
    final berhasil = await kirimAksi(
      context,
      loading: const LoadingPopup(title: 'Membuat Pesanan...'),
      wait: Duration.zero,
      aksi: (api) => api.pesan(
        widget.pangan,
        kurir: namaKurir,
        metodeBayar: MetodeBayar.values[pembayaran],
        total: _total,
      ),
    );
    if (!berhasil || !mounted) return;
    final lihat = await confirmPopup(context, PembeliPopups.pesananDibuat);
    if (mounted) await context.resetTo(PembeliMainScreen(initialIndex: lihat ? 2 : 0));
  }

  @override
  Widget build(BuildContext context) => SempatPage(
        title: ' Detail Transaski',
        titleStyle: AppText.bold(20),
        titleOffset: const Offset(99, 65),
        headerHeight: 200,
        headerColor: AppColors.surface,
        headerChildren: [
          At(21, 120,
              child: LocationCard(
                height: 61,
                pinOffset: const Offset(23, 9),
                textTop: 14,
                trailing: At(302, 21,
                    pin: 1,
                    child: Row(
                      children: [
                        Text('Ubah', style: AppText.book(14, AppColors.primaryDark)),
                        const SempatIcon(AppIcons.chevron, size: 15, color: AppColors.primaryDark),
                      ],
                    )),
                onTap: () async {
                  await context.push<void>(const PilihLokasiScreen());
                  if (mounted) setState(() {});
                },
              )),
        ],
        bottomSpace: 120,
        bottomBar: BottomPanel(
          height: 96,
          child: Stack(
            children: [
              At(21, 21, child: Text('Total Harga', style: AppText.book(14, AppColors.black))),
              At(21, 39, child: Text(rupiah(_total), style: AppText.display(24, AppColors.black))),
              At(201, 21, pin: 1, child: AppButton('Pesan Pangan', width: 179, onTap: _order)),
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.only(left: 19),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              OpsiPengiriman(
                antar: _antar,
                kurirDipilih: _kurir,
                onAntarChanged: (v) => setState(() => _antar = v),
                onKurirChanged: (v) => setState(() => _kurir = v),
              ),
              const SizedBox(height: 18),
              Text('Rincian Pangan', style: AppText.bold(20, AppColors.black)),
              const SizedBox(height: 5),
              FoodSummaryCard(pangan: widget.pangan, width: 365),
              const SizedBox(height: 12),
              InfoCard(
                width: 365,
                height: 198,
                top: 8,
                rows: [
                  InfoRow('Harga Pangan', widget.pangan.harga),
                  InfoRow('Berat', widget.pangan.beratLengkap, gap: 38),
                  const InfoRow.layak(),
                  InfoRow('Masa Tahan', widget.pangan.masaTahan),
                  InfoRow('Di Publikasikan', widget.pangan.terbit),
                ],
              ),
              const SizedBox(height: 18),
              Text('Metode Pembayaran', style: AppText.bold(18, AppColors.black)),
              const SizedBox(height: 10),
              _payment(
                0,
                55,
                const SempatIcon(AppIcons.cash, size: 38, gradient: AppColors.headerGradient),
                'Tunai',
                126,
              ),
              _payment(1, 55, Image.asset(AppAssets.qris, width: 40, height: 40), 'QRIS', 128),
              _payment(2, 62, const SempatIcon(AppIcons.bank, size: 28), 'Transfrer Bank', 129),
            ],
          ),
        ),
      );

  Widget _payment(int i, double iconLeft, Widget icon, String label, double labelLeft) => GestureDetector(
        onTap: () => setState(() => _pembayaran = i),
        child: Container(
          width: context.fluid(365),
          height: 60,
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(12),
            boxShadow: AppShadows.location,
          ),
          foregroundDecoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.primary, width: 2),
          ),
          child: Stack(
            children: [
              At(20, 20,
                  child: SelectBox(
                    selected: _pembayaran == i,
                    radius: 6,
                    border: AppColors.secondary,
                    fill: AppColors.background,
                  )),
              Positioned(left: iconLeft, top: 0, bottom: 0, child: Center(child: icon)),
              At(labelLeft, 18,
                  child: Text(label,
                      style: i == 1
                          ? AppText.poppins(16, FontWeight.w600, AppColors.black)
                          : AppText.bold(16, AppColors.black))),
            ],
          ),
        ),
      );
}
