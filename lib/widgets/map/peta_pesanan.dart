import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import '../../models/pesanan.dart';
import '../../utils/app_assets.dart';
import 'peta_langsung.dart';

/// Peta dengan titik toko dan titik penerima sebuah pesanan.
///
/// Titik penerima tidak ada bila alamatnya disembunyikan server.
class PetaPesanan extends StatelessWidget {
  const PetaPesanan({super.key, required this.pesanan, this.interaktif = true, this.attribution = Alignment.bottomLeft, this.padding = const EdgeInsets.all(70)});

  final Pesanan pesanan;
  final bool interaktif;
  final Alignment attribution;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final toko = pesanan.penjual, penerima = pesanan.pembeli;
    return PetaLangsung(
      titik: [
        LatLng(toko.lat!, toko.lng!),
        if (penerima.lat != null) LatLng(penerima.lat!, penerima.lng!),
      ],
      penanda: [
        Image.asset(AppAssets.markerToko),
        if (penerima.lat != null) Image.asset(AppAssets.avatarUser),
      ],
      interaktif: interaktif,
      padding: padding,
      attribution: attribution,
    );
  }
}
