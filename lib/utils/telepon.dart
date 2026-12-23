import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../widgets/common/data_view.dart';

/// Membuka aplikasi telepon dengan [noHp] sudah terisi.
Future<void> telepon(BuildContext context, String noHp) async {
  var terbuka = false;
  try {
    terbuka = await launchUrl(Uri(scheme: 'tel', path: noHp));
  } on PlatformException {
    // Perangkat tanpa aplikasi telepon, misalnya tablet.
  }
  if (!terbuka && context.mounted) beriPesan(context, 'Tidak ada aplikasi telepon. Nomornya: $noHp');
}
