import 'package:flutter/material.dart';

import '../../../models/dummy_data.dart';
import '../../../utils/extensions.dart';
import '../../../widgets/navigation/nav_bars.dart';
import '../../shared/notifikasi_view.dart';
import '../pembeli_main_screen.dart';
import 'chatbot_screen.dart';

/// Notifikasi pesanan dan bantuan milik pembeli.
class NotifikasiPembeliScreen extends StatelessWidget {
  const NotifikasiPembeliScreen({super.key});

  @override
  Widget build(BuildContext context) => NotifikasiView(
        contoh: DummyData.notifikasiPembeli,
        bottomSpace: 180,
        overlay: [
          PembeliNavBar(index: 0, onTap: (i) => context.resetTo(PembeliMainScreen(initialIndex: i))),
          TanyaYukButton(onTap: () => context.push(const ChatbotScreen())),
        ],
      );
}
