import 'package:flutter/material.dart';

import '../../utils/app_assets.dart';
import '../../utils/extensions.dart';
import '../shared/call_screen.dart';
import '../shared/chat_screen.dart';
import '../shared/tracking_screen.dart';

/// Navigasi pesan, telepon, dan peta dari sisi pembeli.
abstract final class PembeliContacts {
  static const toko = 'Zahran Bakery';
  static const driver = 'Budi Wijaya';

  static List<ChatMessage> pesanToko({required bool bantuan}) => [
        ChatMessage('${bantuan ? 'Bantuan' : 'Pangan'} Sudah saya beri ke\ndriver ya kak'),
        const ChatMessage('baik kak saya tunggu', fromMe: true, gap: 26),
      ];

  static List<ChatMessage> pesanDriver({required bool ended}) => [
        const ChatMessage('Sesuai Alamat  ya pak', fromMe: true),
        const ChatMessage('Baik kak', gap: 35),
        if (ended) ...const [
          ChatMessage('Sudah saya antarkan ya kak', gap: 16),
          ChatMessage('', photo: 'roti_enak', gap: 18),
        ],
      ];

  static void chatToko(BuildContext context, {bool bantuan = false, bool ended = false}) => context.push(ChatScreen(
        name: toko,
        avatar: AppAssets.avatarToko,
        messages: pesanToko(bantuan: bantuan),
        ended: ended,
        onCall: () => callToko(context, bantuan: bantuan),
      ));

  static void chatDriver(BuildContext context, {bool ended = false}) => context.push(ChatScreen(
        name: driver,
        avatar: AppAssets.avatarDriver,
        messages: pesanDriver(ended: ended),
        ended: ended,
        onCall: () => callDriver(context),
      ));

  static void callToko(BuildContext context, {bool bantuan = false}) => context.push(
      CallScreen(role: bantuan ? 'Pemberi Bantuan' : 'Penjual', name: toko, avatar: AppAssets.avatarToko));

  static void callDriver(BuildContext context) =>
      context.push(const CallScreen(role: 'Driver', name: driver, avatar: AppAssets.avatarDriver));

  static void track(BuildContext context, {required bool diantar}) => context.push(TrackingScreen(
        view: diantar ? TrackingView.menujuPembeli : TrackingView.disiapkan,
        name: driver,
        avatar: AppAssets.avatarDriver,
        onChat: () => chatDriver(context),
        onCall: () => callDriver(context),
      ));
}
