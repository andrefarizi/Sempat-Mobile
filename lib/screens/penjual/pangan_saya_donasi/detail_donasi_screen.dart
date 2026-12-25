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
import '../donasi_pangan/pilih_penerima_screen.dart';
import '../penjual_contacts.dart';
import '../penjual_main_screen.dart';
import '../penjual_popups.dart';
import '../status_cards.dart';
import '../../../models/dummy_data.dart';
import '../../../models/pesanan.dart';
import '../../../widgets/common/data_view.dart';
import '../../shared/kontak_pesanan.dart';
import '../rincian_pangan.dart';

enum DonasiStage { menunggu, proses, diantar, selesai }

/// Detail pangan yang didonasikan, dari memilih penerima sampai diterima.
class DetailDonasiScreen extends StatefulWidget {
  const DetailDonasiScreen({super.key, required this.stage, this.pangan = DummyData.rotiEnak});

  /// Tahap pada mode contoh. Dengan server, tahapnya mengikuti pesanan.
  final DonasiStage stage;
  final Pangan pangan;

  @override
  State<DetailDonasiScreen> createState() => _DetailDonasiScreenState();
}

class _DetailDonasiScreenState extends State<DetailDonasiScreen> {
  late DonasiStage _stage = widget.stage;

  Pangan _pangan = DummyData.rotiEnak;

  /// Pesanan dari server; null bila belum ada penerima atau pada mode contoh.
  Pesanan? _pesanan;
  Future<void> Function() _segarkan = () async {};

  Future<void> _next() async {
    final berhasil = await showStatusUpdate(
      context,
      loading: const LoadingPopup(title: 'Memperbarui Status Pembeli'),
      result: const StatusPopup(title: 'Status Pesanan Diperbarui!'),
      aksi: (api) => api.kirimPesanan(_pesanan!.id),
    );
    if (!mounted) return;
    if (_pesanan == null && berhasil) {
      setState(() => _stage = DonasiStage.diantar);
    } else {
      await _segarkan();
    }
  }

  Future<void> _cancel() async {
    if (!await PenjualPopups.confirm(context, PenjualPopups.batalDonasi) || !mounted) return;
    final p = _pesanan;
    final berhasil = await kirimAksi(
      context,
      wait: Duration.zero,
      aksi: (api) => p == null ? api.batalkanPangan(_pangan.id) : api.batalkanPesanan(p.id),
    );
    if (!mounted) return;
    if (!berhasil) return _segarkan();
    await PenjualPopups.confirm(context, PenjualPopups.donasiDibatalkan);
    if (mounted) await context.resetTo(const PenjualMainScreen(initialIndex: 1, donasiTab: true));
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
              null => DonasiStage.menunggu,
              StatusPesanan.disiapkan => DonasiStage.proses,
              StatusPesanan.dikirim => DonasiStage.diantar,
              _ => DonasiStage.selesai,
            };
          }
          return _halaman();
        },
      );

  Widget _halaman() {
    final menunggu = _stage == DonasiStage.menunggu;
    final p = _pesanan;
    return SempatPage(
      title: 'Detail Pangan',
      bottomSpace: menunggu ? 44 : 58,
      onRefresh: _pangan.id == 0 ? null : _segarkan,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 0, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FoodHero(
              foto: _pangan.foto,
              kategori: _pangan.kategori,
              nama: _pangan.nama,
              badge: menunggu
                  ? At(172, 10,
                      pin: 1,
                      child: StatusRibbon(
                        'Menunggu Konfirmasi',
                        color: AppColors.process,
                        width: 176,
                        radius: BorderRadius.circular(24),
                      ))
                  : At(236, 10, pin: 1, child: StatusRibbon.of(p?.status == StatusPesanan.selesai ? StatusPangan.didonasikan : StatusPangan.proses,
                          pill: true)),
            ),
            const SizedBox(height: 20),
            DetailSection(
              title: 'Informasi Pangan',
              color: AppColors.black,
              gap: 10,
              child: InfoCard(
                height: 185,
                rows: [
                  InfoRow('Berat', _pangan.beratLengkap, gap: 38),
                  const InfoRow.layak(),
                  InfoRow('Masa Tahan', _pangan.masaTahan),
                  InfoRow('Di Donasikan', _pangan.terbit),
                ],
              ),
            ),
            const SizedBox(height: 20),
            if (menunggu) ...[
              DetailSection(
                title: 'Penerima Donasi',
                child: EmptyContactCard(
                  title: 'Belum ada Penerima',
                  message: 'Anda belum memilih siapa penerima donasi\npangan ini',
                  buttonLabel: 'Lihat Penerima',
                  onTap: () => context.push(PilihPenerimaScreen(pangan: _pangan)),
                ),
              ),
              const SizedBox(height: 39),
              _cancelButton(),
            ] else ...[
              DetailSection(title: 'Informasi Penerima Donasi', child: _penerima()),
              const SizedBox(height: 31),
              DetailSection(
                title: 'Informasi Driver',
                child: SectionCard(
                  height: 110,
                  children: [
                    PersonTile(
                      top: 27,
                      textDy: -2,
                      actionDy: 4,
                      avatar: AppAssets.avatarDriver,
                      label: p == null ? 'Nama Driver' : 'Pengantaran',
                      name: p?.pengantar ?? PenjualContacts.driver,
                      subtitle: p == null ? 'SPX instant' : 'Antar langsung ke alamat penerima',
                      onCall: p == null ? () => PenjualContacts.callDriver(context) : null,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 31),
              if (p == null || p.pembeli.lat != null) ...[
                DetailSection(
                  title: p == null ? 'Lihat  Driver di Peta' : 'Lihat Penerima di Peta',
                  child: MapPreviewCard(
                    pesanan: p,
                    onDetail: () => p == null ? PenjualContacts.trackDriver(context) : KontakPesanan.lacak(context, p),
                  ),
                ),
                const SizedBox(height: 31),
              ],
              DetailSection(title: 'Status Pesanan Pangan', child: _statusCard(p)),
              if (_stage == DonasiStage.proses) ...[const SizedBox(height: 67), _cancelButton()],
            ],
          ],
        ),
      ),
    );
  }

  Widget _cancelButton() => SizedBox(
        width: context.fluid(362),
        child: AppButton('Batalkan Donasi', style: AppButtonStyle.danger, onTap: _cancel),
      );

  Widget _penerima() {
    final selesai = _stage == DonasiStage.selesai;
    final p = _pesanan;
    return SectionCard(
      height: 281,
      children: [
        PersonTile(
          top: 26,
          textDy: -6,
          avatar: AppAssets.avatarUser,
          label: 'Nama Penerima',
          name: selesai ? 'Nama\nDisembunyikan' : (p?.pembeli.nama ?? 'Panti Asuhan\nFasilkom'),
          onChat: () => p != null
              ? KontakPesanan.chat(context, p)
              : (selesai ? PenjualContacts.chatPantiSelesai(context) : PenjualContacts.chatPanti(context)),
          onCall: p != null
              ? KontakPesanan.call(context, p)
              : (selesai ? null : () => PenjualContacts.callPanti(context)),
        ),
        AddressTile(
          top: 112,
          label: 'Alamat Penerima',
          address: selesai ? 'Alamat Disembunyikan' : (p?.pembeli.alamat ?? 'Jl Setia Budi\nMedan, Sumatera Utara'),
          iconDy: selesai ? 2 : 16,
        ),
        DeliveryTile(top: selesai ? 183 : 210, value: p?.pengantar ?? 'Pengantaran Online', image: AppAssets.kirimAmbil),
      ],
    );
  }

  Widget _statusCard([Pesanan? p]) => switch (_stage) {
        DonasiStage.diantar => const SellerStatusCard(
            width: 362,
            step: 2,
            delivery: true,
            title: 'Donasi Diantar',
            message: 'Status akan berubah selesai\nsetelah penerima mengkonfirmasi',
          ),
        DonasiStage.selesai => const SellerStatusCard(
            width: 362,
            step: 3,
            delivery: true,
            title: 'Pesanan Selesai',
            message: 'Pangan telah diterima oleh\npenerima donasi',
          ),
        _ => SellerStatusCard(
            width: 362,
            step: 1,
            delivery: true,
            message: p == null
                ? 'Driver Segera tiba pastikan donasimu siap'
                : 'Perbarui status saat donasimu mulai diantar',
            onUpdate: _next,
          ),
      };
}
