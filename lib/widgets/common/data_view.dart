import 'dart:async';

import 'package:flutter/material.dart';

import '../../services/api_client.dart';
import '../../services/sempat_api.dart';
import '../../services/session_service.dart';
import '../../themes/app_colors.dart';
import '../../themes/app_text_styles.dart';
import '../popup/loading_ring.dart';
import 'app_button.dart';
import 'sempat_icon.dart';

typedef DataBuilder<T> = Widget Function(BuildContext context, T data, Future<void> Function() segarkan);

/// Memuat data dari server lalu menampilkannya, lengkap dengan keadaan memuat dan gagal.
///
/// Tanpa server ([SessionService.api] null), [contoh] langsung ditampilkan.
class DataView<T> extends StatefulWidget {
  const DataView({super.key, required this.contoh, required this.muat, required this.builder, this.kerangka, this.tiap, this.height = 420});

  final T contoh;
  final Future<T> Function(SempatApi api) muat;
  final DataBuilder<T> builder;

  /// Halaman pembungkus selama data belum ada, supaya tombol kembali tetap tampil.
  final Widget Function(Widget isi)? kerangka;

  /// Jeda penyegaran otomatis, null bila tidak perlu.
  final Duration? tiap;

  /// Tinggi area saat memuat atau gagal.
  final double height;

  @override
  State<DataView<T>> createState() => _DataViewState<T>();
}

class _DataViewState<T> extends State<DataView<T>> with WidgetsBindingObserver {
  T? _data;
  bool _ada = false;
  String? _gagal;
  Timer? _timer;

  /// Hanya jawaban permintaan terakhir yang dipakai.
  int _urutan = 0;

  @override
  void initState() {
    super.initState();
    if (SessionService.api == null) {
      _data = widget.contoh;
      _ada = true;
      return;
    }
    WidgetsBinding.instance.addObserver(this);
    _muat();
    if (widget.tiap case final tiap?) {
      _timer = Timer.periodic(tiap, (_) {
        if (TickerMode.valuesOf(context).enabled && WidgetsBinding.instance.lifecycleState != AppLifecycleState.paused) _muat(diam: true);
      });
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _ada) _muat(diam: true);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    super.dispose();
  }

  /// [diam]: kegagalan tidak diberitahukan karena data lama masih tampil.
  Future<void> _muat({bool diam = false}) async {
    final api = SessionService.api;
    if (api == null) return;
    final urutan = ++_urutan;
    if (_gagal != null) setState(() => _gagal = null);
    try {
      final data = await widget.muat(api);
      if (!mounted || urutan != _urutan) return;
      setState(() {
        _data = data;
        _ada = true;
      });
    } on ApiError catch (e) {
      if (!mounted || urutan != _urutan) return;
      if (!_ada) {
        setState(() => _gagal = e.pesan);
      } else if (!diam) {
        beriPesan(context, e.pesan);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_ada) return widget.builder(context, _data as T, _muat);
    final isi = SizedBox(
      height: widget.height,
      child: Center(
        child: _gagal == null
            ? const LoadingRing(size: 64)
            : KosongView(pesan: _gagal!, aksi: 'Coba Lagi', onAksi: _muat),
      ),
    );
    return widget.kerangka?.call(isi) ?? isi;
  }
}

/// Keterangan saat daftar kosong atau gagal dimuat.
class KosongView extends StatelessWidget {
  const KosongView({super.key, required this.pesan, this.aksi, this.onAksi, this.icon});

  final String pesan;
  final String? aksi;
  final VoidCallback? onAksi;

  /// Nama ikon di `assets/icons`.
  final String? icon;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[SempatIcon(icon!, size: 48, color: AppColors.primarySoft), const SizedBox(height: 12)],
            Text(pesan, textAlign: TextAlign.center, style: AppText.book(14, AppColors.textMuted)),
            if (aksi != null) ...[
              const SizedBox(height: 16),
              AppButton.small(aksi!, onTap: onAksi),
            ],
          ],
        ),
      );
}

OverlayEntry? _pesanAktif;

/// Pesan singkat di atas layar. Tidak menghalangi sentuhan, jadi tombol di bawahnya tetap bisa ditekan.
void beriPesan(BuildContext context, String pesan) {
  void tutup(OverlayEntry entry) {
    if (entry.mounted) entry.remove();
    if (_pesanAktif == entry) _pesanAktif = null;
  }

  if (_pesanAktif case final lama?) tutup(lama);
  late final OverlayEntry baru;
  baru = OverlayEntry(builder: (_) => _PesanSingkat(pesan: pesan, onSelesai: () => tutup(baru)));
  _pesanAktif = baru;
  Overlay.of(context, rootOverlay: true).insert(baru);
}

class _PesanSingkat extends StatefulWidget {
  const _PesanSingkat({required this.pesan, required this.onSelesai});

  final String pesan;
  final VoidCallback onSelesai;

  @override
  State<_PesanSingkat> createState() => _PesanSingkatState();
}

class _PesanSingkatState extends State<_PesanSingkat> {
  late final Timer _timer = Timer(const Duration(milliseconds: 3500), widget.onSelesai);

  @override
  void initState() {
    super.initState();
    _timer;
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Positioned(
        left: 20,
        right: 20,
        top: MediaQuery.paddingOf(context).top + 12,
        child: IgnorePointer(
          child: Semantics(
            liveRegion: true,
            child: Material(
              color: AppColors.primaryDeep,
              borderRadius: BorderRadius.circular(12),
              elevation: 6,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Text(widget.pesan, style: AppText.book(14, Colors.white)),
              ),
            ),
          ),
        ),
      );
}
