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
import '../../../widgets/order/map_preview_card.dart';
import '../../../widgets/popup/app_popup.dart';
import '../penjual_contacts.dart';
import '../penjual_main_screen.dart';
import '../penjual_popups.dart';
import '../status_cards.dart';
import '../../../models/dummy_data.dart';
import '../../../models/pesanan.dart';
import '../../../widgets/common/data_view.dart';
import '../../shared/kontak_pesanan.dart';
import '../rincian_pangan.dart';

enum PenjualanStage { aktif, disiapkan, siapDiambil, terjual }

/// Detail pangan yang dijual, dari menunggu pembeli sampai terjual.
class DetailPenjualanScreen extends StatefulWidget {
  const DetailPenjualanScreen({super.key, required this.stage, this.pangan = DummyData.rotiEnak});

  /// Tahap pada mode contoh. Dengan server, tahapnya mengikuti pesanan.
  final PenjualanStage stage;
  final Pangan pangan;

  @override
  State<DetailPenjualanScreen> createState() => _DetailPenjualanScreenState();
}

class _DetailPenjualanScreenState extends State<DetailPenjualanScreen> {
  late PenjualanStage _stage = widget.stage;

  Pangan _pangan = DummyData.rotiEnak;

  /// Pesanan dari server; null bila belum ada pembeli atau pada mode contoh.
  Pesanan? _pesanan;
  Future<void> Function() _segarkan = () async {};

  bool get _diantar => _pesanan?.antar ?? false;

  Future<void> _next() async {
    final p = _pesanan;
    final berhasil = await showStatusUpdate(
      context,
      loading: const LoadingPopup(title: 'Memperbarui Status Pembeli'),
      result: const StatusPopup(title: 'Status Pesanan Diperbarui!'),
      aksi: (api) => p!.status == StatusPesanan.disiapkan ? api.kirimPesanan(p.id) : api.selesaikanPesanan(p.id),
    );
    if (!mounted) return;
    if (p == null && berhasil) {
      setState(() => _stage = PenjualanStage.values[_stage.index + 1]);
    } else {
      await _segarkan();
    }
  }

  /// Tombol "Refresh Status" saat belum ada pembeli.
  Future<void> _cekPembeli() async {
    if (_pangan.id == 0) return _next();
    await _segarkan();
    if (mounted && _pesanan == null) beriPesan(context, 'Belum ada pembeli');
  }

  Future<void> _cancel() async {
    if (!await PenjualPopups.confirm(context, PenjualPopups.batalPesanan) || !mounted) return;
    final p = _pesanan;
    final berhasil = await kirimAksi(
      context,
      wait: Duration.zero,
      aksi: (api) => p == null ? api.batalkanPangan(_pangan.id) : api.batalkanPesanan(p.id),
    );
    if (!mounted) return;
    if (!berhasil) return _segarkan();
    await PenjualPopups.confirm(context, PenjualPopups.pesananDibatalkan);
    if (mounted) await context.resetTo(const PenjualMainScreen(initialIndex: 1));
  }

  @override
  Widget build(BuildContext context) => DataView<RincianPangan>(
        contoh: (pangan: widget.pangan, pesanan: null),
        muat: (api) => muatRincian(api, widget.pangan),
        tiap: const Duration(seconds: 10),
        kerangka: (isi) => SempatPage(title: 'Detail Pangan', child: isi),
        builder: (_, data, segarkan) {
          _pangan = data.pangan;
          _pesanan = data.pesanan;
          _segarkan = segarkan;
          if (_pangan.id > 0) {
            _stage = switch (_pesanan?.status) {
              null => PenjualanStage.aktif,
              StatusPesanan.disiapkan => PenjualanStage.disiapkan,
              StatusPesanan.dikirim => PenjualanStage.siapDiambil,
              _ => PenjualanStage.terjual,
            };
          }
          return _halaman();
        },
      );

  Widget _halaman() {
    final status = switch (_stage) {
      PenjualanStage.aktif => StatusPangan.aktif,
      PenjualanStage.terjual => StatusPangan.terjual,
      _ => StatusPangan.proses,
    };
    return SempatPage(
      title: 'Detail Pangan',
      bottomSpace: _stage == PenjualanStage.aktif ? 19 : 60,
      onRefresh: _pangan.id == 0 ? null : _segarkan,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 0, 20),
            child: FoodHero(
              foto: _pangan.foto,
              kategori: _pangan.kategori,
              nama: _pangan.nama,
              badge: At(236, 10, pin: 1, child: StatusRibbon.of(status, pill: true)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 20),
            child: DetailSection(
              title: 'Informasi Pangan',
              color: AppColors.black,
              gap: 10,
              child: InfoCard(
                height: 233,
                rows: [
                  InfoRow('Harga Pangan', _pangan.harga),
                  InfoRow('Berat', _pangan.beratLengkap, gap: 38),
                  const InfoRow.layak(),
                  InfoRow('Masa Tahan', _pangan.masaTahan),
                  InfoRow('Di Publikasikan', _pangan.terbit),
                ],
              ),
            ),
          ),
          ...switch (_stage) {
            PenjualanStage.aktif => _aktif(),
            PenjualanStage.disiapkan || PenjualanStage.siapDiambil => _proses(),
            PenjualanStage.terjual => _terjual(),
          },
        ],
      ),
    );
  }

  List<Widget> _aktif() => [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 0, 20),
          child: DetailSection(
            title: 'Pembeli Pangan',
            child: EmptyContactCard(
              title: 'Belum ada Pembeli',
              message: 'Pangan ini masih menunggu pembeli Coba\ncek kembali nanti',
              buttonLabel: 'Refresh Status',
              onTap: _cekPembeli,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: AppButton('Batalkan Pesanan', style: AppButtonStyle.danger, onTap: _cancel),
        ),
      ];

  List<Widget> _proses() {
    final siap = _stage == PenjualanStage.siapDiambil;
    final p = _pesanan;
    final left = siap ? 20.0 : 16.0;
    final width = siap ? 363.0 : 366.0;
    return [
      Padding(
        padding: EdgeInsets.fromLTRB(left, siap ? 20 : 16, 0, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DetailSection(
              title: 'Informasi Pembeli',
              child: SectionCard(
                width: width,
                height: siap ? 353 : 347,
                children: [
                  PersonTile(
                    top: 20,
                    avatar: AppAssets.avatarUser,
                    label: 'Nama Pembeli',
                    name: p?.pembeli.nama ?? PenjualContacts.pembeli,
                    onChat: () => p == null ? PenjualContacts.chatPembeli(context) : KontakPesanan.chat(context, p),
                    onCall: p == null ? () => PenjualContacts.callPembeli(context) : KontakPesanan.call(context, p),
                  ),
                  AddressTile(
                    top: 100,
                    label: 'Alamat Pembeli',
                    address: p == null
                        ? 'Jl Dr Mansyur\nMedan, Sumatera Utara'
                        : (p.pembeli.alamat ?? 'Pembeli mengambil sendiri ke tokomu'),
                  ),
                  DeliveryTile(
                      top: 198, value: _diantar ? p!.kurir! : 'Ambil Sendiri', image: AppAssets.kirimAmbil),
                  PaymentTile(top: 272, value: p?.metodeBayar?.label ?? 'Tunai'),
                ],
              ),
            ),
            // Lokasi pembeli yang mengambil sendiri tidak dibagikan ke penjual.
            if (p == null || p.pembeli.lat != null) ...[
              const SizedBox(height: 15),
              DetailSection(
                title: 'Lihat Pembeli di Peta',
                child: MapPreviewCard(
                  width: width,
                  pesanan: p,
                  onDetail: () => p == null ? PenjualContacts.trackPembeli(context) : KontakPesanan.lacak(context, p),
                ),
              ),
            ],
            const SizedBox(height: 15),
            DetailSection(
              title: 'Status Pesanan Pangan',
              child: SellerStatusCard(
                width: width,
                step: siap ? 2 : 1,
                delivery: _diantar,
                title: siap && _diantar ? 'Pesanan Diantar' : null,
                message: switch ((siap, _diantar)) {
                  (true, true) => 'Status akan berubah selesai\nsetelah pembeli mengkonfirmasi',
                  (true, false) => 'Pangan sudah siap dan menunggu pembeli datang',
                  (false, true) => 'Serahkan pangan ke kurir, lalu perbarui status',
                  (false, false) => 'Pesanan baru masuk dan siap kamu proses',
                },
                onUpdate: siap && _diantar ? null : _next,
              ),
            ),
            if (!siap) ...[
              const SizedBox(height: 45),
              SizedBox(
                width: context.fluid(width),
                child: AppButton('Batalkan Pesanan', style: AppButtonStyle.danger, onTap: _cancel),
              ),
            ],
          ],
        ),
      ),
    ];
  }

  List<Widget> _terjual() => [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 0, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DetailSection(
                title: 'Informasi Pembeli',
                child: SectionCard(
                  height: 312,
                  children: [
                    PersonTile(
                      top: 20,
                      avatar: AppAssets.avatarUser,
                      label: 'Nama Pembeli',
                      name: PenjualContacts.disembunyikan,
                      nameWidth: 220,
                      onChat: () => _pesanan == null
                          ? PenjualContacts.chatPembeliSelesai(context)
                          : KontakPesanan.chat(context, _pesanan!),
                    ),
                    const AddressTile(
                        top: 100, label: 'Alamat Pembeli', address: 'Alamat Disembunyikan', iconDy: 2),
                    DeliveryTile(
                        top: 171, value: _diantar ? _pesanan!.kurir! : 'Ambil Sendiri', image: AppAssets.kirimAmbil),
                    PaymentTile(top: 245, value: _pesanan?.metodeBayar?.label ?? 'Tunai'),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              DetailSection(
                title: 'Status Pesanan Pangan',
                child: SellerStatusCard(
                  width: 362,
                  height: 196,
                  step: 3,
                  delivery: _diantar,
                  title: 'Pesanan Selesai',
                  message: 'Pangan telah diterima oleh pembeli',
                ),
              ),
            ],
          ),
        ),
      ];
}
