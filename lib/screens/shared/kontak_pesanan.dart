import 'package:flutter/material.dart';

import '../../models/pesanan.dart';
import '../../models/user_role.dart';
import '../../services/session_service.dart';
import '../../utils/app_assets.dart';
import '../../utils/extensions.dart';
import '../../utils/telepon.dart';
import 'chat_screen.dart';
import 'tracking_screen.dart';

/// Pesan, telepon, dan peta untuk pesanan dari server, dari sisi penjual maupun pembeli.
abstract final class KontakPesanan {
  static const disembunyikan = 'Nama Disembunyikan';

  static bool get _penjual => SessionService.role == UserRole.penjual;
  static Pihak _lawan(Pesanan p) => _penjual ? p.pembeli : p.penjual;
  static String get _avatar => _penjual ? AppAssets.avatarUser : AppAssets.avatarToko;

  static void chat(BuildContext context, Pesanan p) => context.push<void>(ChatScreen(
        name: _lawan(p).nama ?? disembunyikan,
        avatar: _avatar,
        messages: const [],
        ended: !p.berjalan,
        onCall: call(context, p),
        pesanan: p,
      ));

  /// Null bila nomor lawan bicara tidak dibagikan, misalnya setelah pesanan selesai.
  static VoidCallback? call(BuildContext context, Pesanan p) {
    final noHp = _lawan(p).noHp;
    return noHp == null ? null : () => telepon(context, noHp);
  }

  static void lacak(BuildContext context, Pesanan p) => context.push<void>(TrackingScreen(
        view: p.status == StatusPesanan.dikirim ? TrackingView.menujuPembeli : TrackingView.disiapkan,
        name: p.antar ? p.pengantar : (_lawan(p).nama ?? disembunyikan),
        avatar: p.antar ? AppAssets.avatarDriver : _avatar,
        onChat: () => chat(context, p),
        onCall: call(context, p),
        pesanan: p,
      ));
}
