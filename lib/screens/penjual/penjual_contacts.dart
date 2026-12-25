import 'package:flutter/material.dart';

import '../../utils/app_assets.dart';
import '../../utils/extensions.dart';
import '../shared/call_screen.dart';
import '../shared/chat_screen.dart';
import '../shared/tracking_screen.dart';

/// Navigasi pesan, telepon, dan peta dari sisi penjual.
abstract final class PenjualContacts {
  static const pembeli = 'Muhammad Arief';
  static const panti = 'Panti Asuhan\nFasilkom';
  static const driver = 'Budi Wijaya';
  static const disembunyikan = 'Nama Disembunyikan';
  static const pantiDisembunyikan = 'Nama\nDisembunyikan';

  static const pesanPembeli = [ChatMessage('Halooo'), ChatMessage('Pesanan Sudah Siap', fromMe: true)];
  static const pesanPanti = [
    ChatMessage('Halo Donasi saya tunggu ya'),
    ChatMessage('baik kak semoga bermanfaat', fromMe: true),
  ];

  static void chatPembeli(BuildContext context) => context.push(ChatScreen(
        name: pembeli,
        avatar: AppAssets.avatarUser,
        messages: pesanPembeli,
        onCall: () => callPembeli(context),
      ));

  static void chatPembeliSelesai(BuildContext context) => context.push(const ChatScreen(
        name: disembunyikan,
        avatar: AppAssets.avatarUser,
        messages: pesanPembeli,
        ended: true,
        dividerGap: 27,
      ));

  static void chatPanti(BuildContext context) => context.push(ChatScreen(
        name: panti,
        avatar: AppAssets.avatarUser,
        messages: pesanPanti,
        onCall: () => callPanti(context),
      ));

  static void chatPantiSelesai(BuildContext context) => context.push(const ChatScreen(
        name: pantiDisembunyikan,
        avatar: AppAssets.avatarUser,
        messages: pesanPanti,
        ended: true,
        keepInput: true,
        dividerGap: 27,
      ));

  static void callPembeli(BuildContext context) =>
      context.push(const CallScreen(role: 'Penerima', name: pembeli, avatar: AppAssets.avatarUser));

  static void callPanti(BuildContext context) =>
      context.push(const CallScreen(role: 'Penerima', name: panti, avatar: AppAssets.avatarUser));

  static void callDriver(BuildContext context) =>
      context.push(const CallScreen(role: 'Driver', name: driver, avatar: AppAssets.avatarDriver));

  static void trackPembeli(BuildContext context) => context.push(TrackingScreen(
        view: TrackingView.menujuToko,
        name: pembeli,
        avatar: AppAssets.avatarUser,
        onChat: () => chatPembeli(context),
        onCall: () => callPembeli(context),
      ));

  static void trackDriver(BuildContext context) => context.push(TrackingScreen(
        view: TrackingView.menujuToko,
        name: driver,
        avatar: AppAssets.avatarDriver,
        onCall: () => callDriver(context),
      ));
}
