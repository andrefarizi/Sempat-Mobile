import 'package:flutter/material.dart';

import '../../../models/dummy_data.dart';
import '../../../utils/extensions.dart';
import '../../../widgets/navigation/nav_bars.dart';
import '../../shared/notifikasi_view.dart';
import '../penjual_main_screen.dart';

/// Notifikasi penjualan dan donasi milik penjual.
class NotifikasiPenjualScreen extends StatelessWidget {
  const NotifikasiPenjualScreen({super.key});

  @override
  Widget build(BuildContext context) => NotifikasiView(
        contoh: DummyData.notifikasiPenjual,
        overlay: [PenjualNavBar(index: 0, onTap: (i) => context.resetTo(PenjualMainScreen(initialIndex: i)))],
      );
}
