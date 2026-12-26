import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../models/pesanan.dart';
import '../../services/api_client.dart';
import '../../services/session_service.dart';
import '../../utils/app_assets.dart';
import 'peta_langsung.dart';

/// Peta dengan titik toko, titik penerima, dan rute jalan sebuah pesanan.
///
/// Titik penerima tidak ada bila alamatnya disembunyikan server.
class PetaPesanan extends StatefulWidget {
  const PetaPesanan({super.key, required this.pesanan, this.interaktif = true, this.attribution = Alignment.bottomLeft, this.padding = const EdgeInsets.all(70)});

  final Pesanan pesanan;
  final bool interaktif;
  final Alignment attribution;
  final EdgeInsets padding;

  @override
  State<PetaPesanan> createState() => _PetaPesananState();
}

class _PetaPesananState extends State<PetaPesanan> {
  final _peta = MapController();
  List<LatLng>? _rute;
  bool _digeser = false;

  @override
  void initState() {
    super.initState();
    _muatRute();
  }

  @override
  void didUpdateWidget(PetaPesanan lama) {
    super.didUpdateWidget(lama);
    if (lama.pesanan.id != widget.pesanan.id) {
      _rute = null;
      _muatRute();
    }
  }

  @override
  void dispose() {
    _peta.dispose();
    super.dispose();
  }

  Future<void> _muatRute() async {
    final id = widget.pesanan.id;
    if (widget.pesanan.pembeli.lat == null) return;
    try {
      final rute = await SessionService.api!.rutePesanan(id);
      if (!mounted || id != widget.pesanan.id) return;
      setState(() => _rute = rute);
      // Rute bisa memutar keluar dari layar. Jangan digerakkan bila pengguna sudah menggeser petanya.
      if (!_digeser) _peta.fitCamera(muatSemua(rute, widget.padding));
    } on ApiError {
      // Garis lurus tetap dipakai.
    }
  }

  @override
  Widget build(BuildContext context) {
    final toko = widget.pesanan.penjual, penerima = widget.pesanan.pembeli;
    return PetaLangsung(
      controller: _peta,
      titik: [
        LatLng(toko.lat!, toko.lng!),
        if (penerima.lat != null) LatLng(penerima.lat!, penerima.lng!),
      ],
      penanda: [
        Image.asset(AppAssets.markerToko),
        if (penerima.lat != null) Image.asset(AppAssets.avatarUser),
      ],
      rute: _rute,
      interaktif: widget.interaktif,
      onBerhenti: (_) => _digeser = true,
      padding: widget.padding,
      attribution: widget.attribution,
    );
  }
}
