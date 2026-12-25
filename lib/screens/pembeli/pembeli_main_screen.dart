import 'package:flutter/material.dart';

import '../../utils/extensions.dart';
import '../../widgets/navigation/nav_bars.dart';
import 'daftar_pangan_pesan/daftar_pangan_screen.dart';
import 'homepage_chatbot/beranda_pembeli_screen.dart';
import 'homepage_chatbot/chatbot_screen.dart';
import 'pesanan_screen.dart';
import 'profil_pembeli/profil_pembeli_screen.dart';

/// Kerangka utama pembeli dengan navbar Beranda, Pangan, Pesanan, Profil.
class PembeliMainScreen extends StatefulWidget {
  const PembeliMainScreen({super.key, this.initialIndex = 0, this.bantuanTab = false, this.selesai = false});

  final int initialIndex;

  /// Membuka tab Bantuan pada halaman Pesanan.
  final bool bantuanTab;

  /// Membuka filter Selesai pada halaman Pesanan.
  final bool selesai;

  @override
  State<PembeliMainScreen> createState() => _PembeliMainScreenState();
}

class _PembeliMainScreenState extends State<PembeliMainScreen> {
  late int _index = widget.initialIndex;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Stack(
          children: [
            Positioned.fill(
              child: switch (_index) {
                0 => BerandaPembeliScreen(onSeeAll: () => setState(() => _index = 1)),
                1 => const DaftarPanganScreen(),
                2 => PesananScreen(bantuan: widget.bantuanTab, selesai: widget.selesai),
                _ => const ProfilPembeliScreen(),
              },
            ),
            PembeliNavBar(index: _index, onTap: (i) => setState(() => _index = i)),
            TanyaYukButton(onTap: () => context.push(const ChatbotScreen())),
          ],
        ),
      );
}
