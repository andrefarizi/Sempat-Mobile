import 'package:flutter/material.dart';

import '../../models/dummy_data.dart';
import '../../themes/app_colors.dart';
import '../../themes/app_shadows.dart';
import '../../themes/app_text_styles.dart';
import '../../utils/app_assets.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/at.dart';
import '../../widgets/common/sempat_page.dart';
import '../../widgets/food/food_cards.dart';
import '../../widgets/map/map_widgets.dart';
import '../../widgets/order/contact_card.dart';
import '../../widgets/order/detail_section.dart';
import '../../widgets/order/info_card.dart';
import '../../widgets/order/location_card.dart';
import '../../widgets/order/status_stepper.dart';
import '../shared/tracking_screen.dart' show MotorMarker;
import 'pembeli_contacts.dart';
import '../../utils/extensions.dart';
import '../../models/pangan.dart';
import '../../models/pesanan.dart';
import '../../widgets/common/data_view.dart';
import '../../widgets/map/peta_pesanan.dart';
import '../shared/kontak_pesanan.dart';

enum PesananStage { disiapkan, perjalanan, sampai, selesai }

/// Isi halaman detail yang sama untuk pembelian dan bantuan.
class PesananDetailView extends StatelessWidget {
  const PesananDetailView({
    super.key,
    required this.stage,
    required this.bantuan,
    required this.onRefresh,
    required this.onConfirm,
    this.pesanan,
  });

  final PesananStage stage;
  final bool bantuan;
  final VoidCallback onRefresh;
  final VoidCallback onConfirm;

  /// Pesanan dari server; null pada mode contoh.
  final Pesanan? pesanan;

  bool get _antar => pesanan?.antar ?? true;

  /// Kurir bisa tiba lebih cepat dari perkiraan, jadi penerimaan boleh dikonfirmasi sejak dikirim.
  bool get _bisaKonfirmasi =>
      stage == PesananStage.sampai || (pesanan != null && stage == PesananStage.perjalanan);

  /// Peta tetap terang selama pembeli masih perlu menuju toko.
  bool get _petaGelap => _tiba && (_antar || stage == PesananStage.selesai);

  bool get _tiba => stage == PesananStage.sampai || stage == PesananStage.selesai;
  double get _gap => _tiba ? 30 : 15;

  String get _pesan => !_antar && _tiba
      ? (stage == PesananStage.sampai ? 'Pangan sudah siap, yuk ambil di toko' : 'Pangan sudah kamu ambil')
      : switch ((stage, bantuan)) {
        (PesananStage.disiapkan, false) => 'Pesanan Sedang Disiapkan Oleh Penjual',
        (PesananStage.disiapkan, true) => 'Bantuan Sedang Disiapkan Oleh Penjual',
        (PesananStage.perjalanan, false) => 'Pesanan anda sedang dalam perjalanan',
        (PesananStage.perjalanan, true) => 'Bantuan Sedang sedang dalam perjalanan',
        (PesananStage.sampai, true) => 'Bantuan Anda Telah Sampai',
        _ => 'Pesanan Anda Telah Sampai',
      };

  @override
  Widget build(BuildContext context) => SempatPage(
        title: bantuan ? ' Detail Bantuan' : ' Detail Transaksi',
        titleStyle: AppText.bold(20),
        titleOffset: const Offset(99, 65),
        headerHeight: 117,
        headerColor: AppColors.surface,
        bottomSpace: 0,
        child: Stack(
          children: [
            Positioned(left: 0, right: 0, top: 0, height: 225, child: ClipRect(child: _map(context))),
            Container(
              margin: const EdgeInsets.only(top: 201),
              width: double.infinity,
              padding: EdgeInsets.fromLTRB(16, 19, 0, _tiba ? 159 : 133),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                boxShadow: AppShadows.panel,
              ),
              child: _content(context),
            ),
          ],
        ),
      );

  /// Potongan peta di bawah header, koordinat frame dikurangi 117.
  Widget _map(BuildContext context) => Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: pesanan != null
                ? IgnorePointer(
                    child: PetaPesanan(
                      pesanan: pesanan!,
                      interaktif: false,
                      attribution: const Alignment(-1, .7),
                      // Ruang di atas untuk label status dan penanda setinggi 70.
                      padding: const EdgeInsets.fromLTRB(50, 112, 50, 48),
                    ),
                  )
                : stage == PesananStage.disiapkan
                ? MapCanvas(
                    size: const Size(402, 225),
                    layers: const [MapImage(offset: Offset(-21, -117), size: 573)],
                    markers: [
                      (const Rect.fromLTWH(120, 20, 148, 28), const MapChip('Sedang Disiapkan', width: 148)),
                      (const Rect.fromLTWH(158, 48, 72, 74), Image.asset(AppAssets.markerToko)),
                    ],
                  )
                : MapCanvas(
                    size: const Size(402, 225),
                    layers: const [
                      MapImage(offset: Offset(-38, -112), size: 573),
                      At(196, 74, child: RouteLine.header()),
                    ],
                    markers: [
                      if (!_tiba) ...const [
                        (Rect.fromLTWH(103, 25, 148, 28), MapChip('Dalam Perjalanan', width: 148)),
                        (Rect.fromLTWH(117, 39, 99, 71), MotorMarker()),
                      ],
                    ],
                  ),
          ),
          if (pesanan != null && !_petaGelap)
            Positioned(
              left: 0,
              right: 0,
              top: 14,
              child: Center(
                child: MapChip(
                  switch (stage) {
                    PesananStage.disiapkan => 'Sedang Disiapkan',
                    PesananStage.perjalanan => 'Dalam Perjalanan',
                    _ => 'Siap Diambil',
                  },
                  width: 148,
                ),
              ),
            ),
          if (_petaGelap)
            Positioned.fill(child: ColoredBox(color: Colors.black.withValues(alpha: .6)))
          else
            At(249, 151,
                pin: 1,
                child: AppButton.small(
                  'Lihat Detail',
                  width: 140,
                  onTap: () => pesanan == null
                      ? PembeliContacts.track(context, diantar: stage == PesananStage.perjalanan)
                      : KontakPesanan.lacak(context, pesanan!),
                )),
        ],
      );

  Widget _content(BuildContext context) {
    final gap = SizedBox(height: _gap);
    final p = pesanan;
    final pangan = p?.pangan ?? DummyData.rotiEnak;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: context.fluid(370),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(bantuan ? 'Status Bantuan Pangan' : 'Status Pesanan Pangan', style: AppText.bold(20)),
              if (!_tiba)
                GestureDetector(
                  onTap: onRefresh,
                  child: Text(
                    'Refresh Status',
                    style: AppText.bold(16, AppColors.primaryDark)
                        .copyWith(decoration: TextDecoration.underline),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 7),
        _statusCard(),
        gap,
        DetailSection(
          title: 'Rincian Pangan',
          color: AppColors.black,
          gap: 5,
          child: FoodSummaryCard(pangan: pangan),
        ),
        const SizedBox(height: 12),
        InfoCard(
          width: 370,
          height: bantuan ? 161 : 198,
          top: 8,
          rows: [
            if (!bantuan) InfoRow('Harga Pesanan', _total),
            InfoRow('Berat', pangan.beratLengkap, gap: 38),
            const InfoRow.layak(),
            InfoRow('Masa Tahan', pangan.masaTahan),
            InfoRow('Di Pesan Pada', p == null ? '17 Agustus 2026' : tanggal(p.dibuat)),
          ],
        ),
        gap,
        if (!bantuan) ...[_payment(), gap],
        DetailSection(title: bantuan ? 'Informasi Pemberi Pangan' : 'Informasi Penjual', child: _toko(context)),
        if (_antar) ...[
          gap,
          DetailSection(title: 'Informasi Driver', child: _driver(context)),
          gap,
          DetailSection(
            title: 'Lokasi Pengantaran',
            color: AppColors.black,
            gap: 8,
            child: LocationCard(
              width: !bantuan && stage != PesananStage.disiapkan ? 360 : 370,
              address: p?.pembeli.alamat,
            ),
          ),
        ],
      ],
    );
  }

  String get _total => pesanan == null ? 'Rp 24.000' : rupiah(pesanan!.total);

  Widget _statusCard() => SectionCard(
        width: 370,
        height: _tiba || _bisaKonfirmasi ? 184 : 154,
        children: [
          At(0, 0,
              w: 370,
              grow: 1,
              child: StatusStepper(
                step: switch (stage) { PesananStage.disiapkan => 1, PesananStage.perjalanan => 2, _ => 3 },
                delivery: _antar,
                boldCurrent: !bantuan,
                dimLastLine: true,
              )),
          At(0, _tiba || _bisaKonfirmasi ? 96 : 110,
              w: 365,
              grow: 1,
              child: Text(_pesan, textAlign: TextAlign.center, style: AppText.book(14, AppColors.black))),
          if (_bisaKonfirmasi)
            At(108, 123, pin: .5, child: AppButton.small(stage == PesananStage.sampai ? 'Konfirmasi' : 'Sudah Diterima', width: 150, onTap: onConfirm)),
          if (stage == PesananStage.selesai)
            const At(0, 133,
                w: 366,
                grow: 1,
                child: DividerLabel('Pesanan Selesai', lineWidth: 87, gap: 20, color: AppColors.primary)),
        ],
      );

  Widget _payment() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Metode Pembayaran', style: AppText.bold(18, AppColors.black)),
          const SizedBox(height: 5),
          SectionCard(
            width: 370,
            height: 100,
            children: [
              PaymentTile(top: 17, left: 18, value: pesanan?.metodeBayar?.label ?? 'Tunai'),
              At(18, 64,
                  child: Text.rich(TextSpan(
                    style: AppText.book(14, AppColors.black),
                    children: [
                      TextSpan(
                          text: (pesanan?.metodeBayar ?? MetodeBayar.tunai) == MetodeBayar.tunai
                              ? 'Siapkan Uang tunai anda senilai '
                              : 'Bayar langsung ke penjual senilai '),
                      TextSpan(text: _total, style: AppText.bold(14, AppColors.black)),
                    ],
                  ))),
            ],
          ),
        ],
      );

  Widget _toko(BuildContext context) {
    final selesai = stage == PesananStage.selesai;
    final p = pesanan;
    return SectionCard(
      width: 370,
      height: 192,
      children: [
        PersonTile(
          top: 20,
          avatar: AppAssets.avatarToko,
          label: bantuan ? 'Nama Pemberi Pangan' : 'Nama Penjual Pangan',
          name: p?.penjual.nama ?? 'Zahran Bakery',
          onChat: () => p == null
              ? PembeliContacts.chatToko(context, bantuan: bantuan, ended: selesai)
              : KontakPesanan.chat(context, p),
          onCall: p != null
              ? KontakPesanan.call(context, p)
              : selesai && !bantuan
                  ? null
                  : () => PembeliContacts.callToko(context, bantuan: bantuan),
        ),
        AddressTile(
          top: 100,
          label: bantuan ? 'Alamat Pemberi' : 'Alamat Penjual',
          address: p?.penjual.alamat ?? 'Jl Setia Budi\nMedan, Sumatera Utara',
        ),
      ],
    );
  }

  Widget _driver(BuildContext context) {
    final selesai = stage == PesananStage.selesai;
    return SectionCard(
      width: 370,
      height: 110,
      children: [
        PersonTile(
          top: 27,
          textDy: -2,
          actionDy: 6,
          avatar: AppAssets.avatarDriver,
          label: pesanan == null ? 'Nama Driver' : 'Pengantaran',
          name: pesanan?.pengantar ?? PembeliContacts.driver,
          subtitle: pesanan == null ? 'SPX instant' : (pesanan!.sisaWaktu ?? 'Menunggu dikirim penjual'),
          // Aplikasi belum tersambung ke kurir, jadi kurir hanya bisa dihubungi lewat penjual.
          onChat: pesanan == null ? () => PembeliContacts.chatDriver(context, ended: selesai) : null,
          onCall: pesanan != null || (selesai && !bantuan) ? null : () => PembeliContacts.callDriver(context),
        ),
      ],
    );
  }
}

/// Tahap yang dilihat pembeli untuk [p].
PesananStage tahapDari(Pesanan p) => switch (p.status) {
      StatusPesanan.disiapkan => PesananStage.disiapkan,
      StatusPesanan.dikirim when p.antar && p.estimasiTiba!.isAfter(DateTime.now()) => PesananStage.perjalanan,
      StatusPesanan.dikirim => PesananStage.sampai,
      _ => PesananStage.selesai,
    };

/// [PesananDetailView] yang mengikuti pesanan [id] di server.
class PesananLangsungView extends StatelessWidget {
  const PesananLangsungView({super.key, required this.awal, required this.onConfirm});

  final Pesanan awal;
  final Future<void> Function(Pesanan) onConfirm;

  @override
  Widget build(BuildContext context) {
    Widget kerangka(Widget isi) => SempatPage(
          title: awal.bantuan ? ' Detail Bantuan' : ' Detail Transaksi',
          titleStyle: AppText.bold(20),
          titleOffset: const Offset(99, 65),
          headerHeight: 117,
          headerColor: AppColors.surface,
          child: isi,
        );
    return DataView<Pesanan>(
      contoh: awal,
      muat: (api) => api.pesanan(awal.id),
      tiap: const Duration(seconds: 10),
      kerangka: kerangka,
      builder: (_, p, segarkan) => p.status == StatusPesanan.dibatalkan
          ? kerangka(SizedBox(
              height: 420,
              child: Center(
                child: KosongView(
                    pesan: '${p.bantuan ? 'Bantuan' : 'Pesanan'} ini dibatalkan oleh penjual.\n'
                        '${p.bantuan ? 'Pengajuanmu kembali menunggu penjual lain.' : 'Kamu bisa memesan pangan lain.'}'),
              ),
            ))
          : PesananDetailView(
              stage: tahapDari(p),
              bantuan: p.bantuan,
              pesanan: p,
              onRefresh: () async {
                await segarkan();
                if (context.mounted) beriPesan(context, 'Status sudah yang terbaru');
              },
              onConfirm: () => onConfirm(p),
            ),
    );
  }
}
