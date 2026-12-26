import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../models/dummy_data.dart';
import '../../models/pengguna.dart';
import '../../services/api_client.dart';
import '../../services/session_service.dart';
import '../../themes/app_colors.dart';
import '../../themes/app_shadows.dart';
import '../../themes/app_text_styles.dart';
import '../../utils/app_assets.dart';
import '../../utils/extensions.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/app_field.dart';
import '../../widgets/common/at.dart';
import '../../widgets/common/back_pill.dart';
import '../../widgets/common/data_view.dart';
import '../../widgets/common/sempat_page.dart';
import '../../widgets/map/map_widgets.dart';
import '../../widgets/map/peta_langsung.dart';
import '../../widgets/popup/app_popup.dart';
import '../../services/sempat_api.dart';
import '../../services/lokasi_service.dart';

/// Isi panel bawah pada peta pemilihan alamat.
enum PilihAlamatMode {
  /// Pendaftaran: tombol Konfirmasi + catatan.
  daftar,

  /// Profil penjual: hanya tombol Konfirmasi Alamat.
  usaha,

  /// Pembeli: isian detail lokasi + Konfirmasi.
  lokasi,
}

/// Menyimpan [alamat] sebagai alamat utama akun, untuk `kirimAksi`.
Future<void> Function(SempatApi) simpanAlamat(Alamat alamat) => (api) async =>
    SessionService.perbarui(SessionService.pengguna!.denganAlamat(await api.tambahAlamat(alamat)));

/// Memilih alamat di peta. Mengembalikan [Alamat] bila dikonfirmasi.
class PilihAlamatScreen extends StatefulWidget {
  const PilihAlamatScreen({super.key, this.mode = PilihAlamatMode.daftar, this.awal});

  final PilihAlamatMode mode;

  /// Titik yang sudah dipilih sebelumnya.
  final Alamat? awal;

  @override
  State<PilihAlamatScreen> createState() => _PilihAlamatScreenState();
}

class _PilihAlamatScreenState extends State<PilihAlamatScreen> {
  final _peta = MapController();
  final _cari = TextEditingController();
  final _detail = TextEditingController();
  late LatLng _titik = widget.awal == null ? pusatMedan : LatLng(widget.awal!.lat, widget.awal!.lng);

  /// Alamat untuk [_titik]; null selama belum diketahui.
  late Alamat? _alamat = widget.awal;
  List<Alamat>? _hasil;
  bool _mencari = false;
  bool _membacaGps = false;
  Timer? _tunda;

  @override
  void dispose() {
    _tunda?.cancel();
    _peta.dispose();
    _cari.dispose();
    _detail.dispose();
    super.dispose();
  }

  /// Alamat baru dicari setelah peta diam sebentar, agar server peta tidak dibanjiri.
  void _digeser(LatLng titik) {
    setState(() {
      _titik = titik;
      _alamat = null;
      _hasil = null;
    });
    _tunda?.cancel();
    _tunda = Timer(const Duration(milliseconds: 900), () async {
      try {
        final alamat = await SessionService.api!.alamatDiTitik(titik.latitude, titik.longitude);
        if (mounted && titik == _titik) setState(() => _alamat = alamat);
      } on ApiError {
        // Dicoba lagi saat tombol Konfirmasi ditekan.
      }
    });
  }

  Future<void> _cariAlamat(String kata) async {
    final api = SessionService.api;
    if (api == null) return;
    if (kata.trim().length < 3) return beriPesan(context, 'Ketik minimal 3 huruf');
    setState(() => _mencari = true);
    try {
      final hasil = await api.cariAlamat(kata.trim());
      if (mounted) setState(() => _hasil = hasil);
    } on ApiError catch (e) {
      if (mounted) beriPesan(context, e.pesan);
    } finally {
      if (mounted) setState(() => _mencari = false);
    }
  }

  void _pilihHasil(Alamat a) {
    _tunda?.cancel();
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _alamat = a;
      _titik = LatLng(a.lat, a.lng);
      _hasil = null;
    });
    _peta.move(_titik, 17);
  }

  Future<void> _pakaiGps() async {
    setState(() => _membacaGps = true);
    try {
      final titik = await LokasiService.sekarang();
      if (!mounted) return;
      _peta.move(titik, 17);
      _digeser(titik);
    } on LokasiError catch (e) {
      if (mounted) beriPesan(context, e.pesan);
    } finally {
      if (mounted) setState(() => _membacaGps = false);
    }
  }

  Future<void> _konfirmasi() async {
    _tunda?.cancel();
    var alamat = _alamat;
    if (SessionService.api == null) {
      alamat = Alamat(alamat: DummyData.alamatPembeli, lat: _titik.latitude, lng: _titik.longitude);
    } else if (alamat == null) {
      await kirimAksi(
        context,
        loading: const LoadingPopup(title: 'Membaca Alamat...'),
        aksi: (api) async => alamat = await api.alamatDiTitik(_titik.latitude, _titik.longitude),
      );
    }
    if (alamat != null && mounted) context.pop(alamat!.denganDetail(_detail.text.trim()));
  }

  @override
  Widget build(BuildContext context) {
    final shift = context.topShift;
    final langsung = SessionService.api != null;
    return Scaffold(
      body: Stack(
        children: [
          if (langsung) ...[
            Positioned.fill(
              child: PetaLangsung(
                controller: _peta,
                titik: [_titik],
                onBerhenti: _digeser,
                attribution: const Alignment(1, -.55),
              ),
            ),
            // Ujung bawah pin berada tepat di tengah peta.
            const Center(
              child: IgnorePointer(
                child: SizedBox(height: 132, child: Align(alignment: Alignment.topCenter, child: LocationPin())),
              ),
            ),
          ] else
            const Positioned.fill(
              child: MapCanvas(
                size: Size(402, 874),
                layers: [MapImage(asset: AppAssets.mapJalan, offset: Offset(-232, 54), size: 868)],
                markers: [(Rect.fromLTWH(157, 314, 83, 64), LocationPin())],
              ),
            ),
          const Positioned(left: 0, right: 0, top: 0, child: StatusStrip()),
          At(20, 60 + shift, child: const BackPill()),
          At(20, 120 + shift,
              child: SearchBox(
                hint: _mencari ? 'Mencari...' : 'Cari Lokasi',
                shadow: AppShadows.soft,
                controller: _cari,
                onSubmitted: _cariAlamat,
              )),
          if (langsung) At(20, 183 + shift, w: 362, grow: 1, child: _keterangan()),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (langsung)
                  Padding(
                    padding: const EdgeInsets.only(right: 20, bottom: 16),
                    child: _TombolGps(sibuk: _membacaGps, onTap: _pakaiGps),
                  ),
                _panel(context),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Hasil pencarian, atau alamat titik yang sedang dipilih.
  Widget _keterangan() {
    final hasil = _hasil;
    return Material(
      color: AppColors.background,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      elevation: 2,
      child: hasil == null || hasil.isEmpty
          ? Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                hasil != null
                    ? 'Alamat tidak ditemukan. Coba kata lain atau geser petanya.'
                    : (_alamat?.alamat ?? 'Geser peta sampai pin berada di lokasimu'),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppText.light(12, AppColors.black),
              ),
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final a in hasil)
                  InkWell(
                    onTap: () => _pilihHasil(a),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.field))),
                      child: Text(a.alamat,
                          maxLines: 2, overflow: TextOverflow.ellipsis, style: AppText.light(12, AppColors.black)),
                    ),
                  ),
              ],
            ),
    );
  }

  Widget _panel(BuildContext context) => switch (widget.mode) {
        PilihAlamatMode.daftar => BottomPanel(
            child: Stack(
              children: [
                At(20, 19, w: 362, grow: 1, child: AppButton('Konfirmasi', onTap: _konfirmasi)),
                Positioned(
                  left: 0,
                  right: 0,
                  top: 80,
                  child: Text('Kamu juga bisa mengubah alamatmu nanti di aplikasi',
                      textAlign: TextAlign.center, style: AppText.light(12, AppColors.black)),
                ),
              ],
            ),
          ),
        PilihAlamatMode.usaha => BottomPanel(
            height: 102,
            child: Stack(children: [At(20, 19, w: 362, grow: 1, child: AppButton('Konfirmasi Alamat', onTap: _konfirmasi))]),
          ),
        PilihAlamatMode.lokasi => BottomPanel(
            height: 241,
            child: Stack(
              children: [
                At(20, 19, child: Text('Detail Lokasi', style: AppText.book(14, AppColors.black))),
                At(20, 40,
                    w: 362,
                    grow: 1,
                    child: AppField(
                        controller: _detail, hint: 'Masukkan Detail Lokasi', height: 101, multiline: true, maxLength: 300)),
                At(20, 153, w: 362, grow: 1, child: AppButton('Konfirmasi', onTap: _konfirmasi)),
              ],
            ),
          ),
      };
}

/// Tombol bulat untuk memindahkan pin ke lokasi ponsel.
class _TombolGps extends StatelessWidget {
  const _TombolGps({required this.sibuk, required this.onTap});

  final bool sibuk;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: 'Pakai lokasi saya sekarang',
        child: Material(
          color: AppColors.background,
          shape: const CircleBorder(side: BorderSide(color: AppColors.primary)),
          elevation: 3,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: sibuk ? null : onTap,
            child: SizedBox.square(
              dimension: 52,
              child: sibuk
                  ? const Padding(
                      padding: EdgeInsets.all(15),
                      child: CircularProgressIndicator(strokeWidth: 2.5, color: AppColors.primary),
                    )
                  : const Icon(Icons.my_location, size: 26, color: AppColors.primaryDark),
            ),
          ),
        ),
      );
}
