import 'package:flutter/material.dart';

import '../../widgets/navigation/nav_bars.dart';
import 'homepage/beranda_penjual_screen.dart';
import 'pangan_saya_penjual_screen.dart';
import 'profil_penjual/profil_penjual_screen.dart';

/// Kerangka utama penjual dengan navbar Beranda, Pangan, Profil.
class PenjualMainScreen extends StatefulWidget {
  const PenjualMainScreen({super.key, this.initialIndex = 0, this.donasiTab = false, this.filter = 0});

  final int initialIndex;

  /// Membuka tab Donasi pada halaman Pangan.
  final bool donasiTab;

  /// Filter awal halaman Pangan: 0 Aktif, 1 Proses, 2 Selesai.
  final int filter;

  @override
  State<PenjualMainScreen> createState() => _PenjualMainScreenState();
}

class _PenjualMainScreenState extends State<PenjualMainScreen> {
  late int _index = widget.initialIndex;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Stack(
          children: [
            Positioned.fill(
              child: switch (_index) {
                0 => BerandaPenjualScreen(onSeeAll: () => setState(() => _index = 1)),
                1 => PanganSayaPenjualScreen(donasi: widget.donasiTab, filter: widget.filter),
                _ => const ProfilPenjualScreen(),
              },
            ),
            PenjualNavBar(index: _index, onTap: (i) => setState(() => _index = i)),
          ],
        ),
      );
}
