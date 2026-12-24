import 'dart:async';

import 'package:flutter/material.dart';

import '../../themes/app_colors.dart';
import '../../themes/app_shadows.dart';
import '../../themes/app_text_styles.dart';
import '../../utils/app_assets.dart';
import '../../utils/extensions.dart';
import '../../widgets/common/app_field.dart';
import '../../widgets/common/at.dart';
import '../../widgets/common/back_pill.dart';
import '../../widgets/common/sempat_icon.dart';
import '../../widgets/common/sempat_page.dart';
import '../../widgets/food/food_photo.dart';
import '../../widgets/order/contact_card.dart';
import '../../widgets/order/status_stepper.dart';
import '../../models/dummy_data.dart';
import '../../models/pangan.dart';
import '../../models/pesanan.dart';
import '../../services/api_client.dart';
import '../../services/session_service.dart';
import '../../widgets/common/data_view.dart';

/// Satu gelembung pesan. [gap] adalah jarak dari pesan sebelumnya.
class ChatMessage {
  const ChatMessage(this.text, {this.fromMe = false, this.gap = 17, this.photo});

  final String text;
  final bool fromMe;
  final double gap;
  final String? photo;
}

/// Layar pesan antara penjual, pembeli, penerima, dan driver.
class ChatScreen extends StatefulWidget {
  const ChatScreen({
    super.key,
    required this.name,
    required this.avatar,
    required this.messages,
    this.onCall,
    this.ended = false,
    this.keepInput = false,
    this.dividerGap = 18,
    this.pesanan,
  });

  final String name;
  final String avatar;
  final List<ChatMessage> messages;
  final VoidCallback? onCall;

  /// Sesi berakhir: muncul pembatas dan kolom ketik disembunyikan.
  final bool ended;

  /// Kolom ketik tetap tampil walau sesi berakhir.
  final bool keepInput;

  /// Jarak pembatas akhir sesi dari pesan terakhir.
  final double dividerGap;

  /// Pesanan yang dibicarakan. Bila ada, pesan diambil dan dikirim lewat server.
  final Pesanan? pesanan;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  late final _messages = [...widget.messages];
  final _input = TextEditingController();
  final _gulir = ScrollController();
  late bool _ended = widget.ended;
  Timer? _timer;

  /// Id pesan terakhir yang sudah diterima dari server.
  int _terakhir = 0;
  bool _mengambil = false;
  bool _mengirim = false;

  @override
  void initState() {
    super.initState();
    if (widget.pesanan == null) return;
    _ambil();
    _timer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!_ended && WidgetsBinding.instance.lifecycleState != AppLifecycleState.paused) _ambil(diam: true);
    });
  }

  Future<void> _ambil({bool diam = false}) async {
    if (_mengambil) return;
    _mengambil = true;
    try {
      final hasil = await SessionService.api!.obrolan(widget.pesanan!.id, setelah: _terakhir);
      if (!mounted) return;
      setState(() {
        _ended = hasil.berakhir;
        _messages.addAll([for (final p in hasil.pesan) ChatMessage(p.isi, fromMe: p.dariSaya)]);
        if (hasil.pesan.isNotEmpty) _terakhir = hasil.pesan.last.id;
      });
      if (hasil.pesan.isNotEmpty) _keBawah();
    } on ApiError catch (e) {
      if (mounted && !diam) beriPesan(context, e.pesan);
    } finally {
      _mengambil = false;
    }
  }

  void _keBawah() => WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_gulir.hasClients) _gulir.jumpTo(_gulir.position.maxScrollExtent);
      });

  Future<void> _kirim(String text) async {
    if (_mengirim) return;
    _mengirim = true;
    try {
      await SessionService.api!.kirimPesan(widget.pesanan!.id, text);
      _input.clear();
      await _ambil();
    } on ApiError catch (e) {
      if (mounted) beriPesan(context, e.pesan);
    } finally {
      _mengirim = false;
    }
  }

  void _send() {
    final text = _input.text.trim();
    if (text.isEmpty) return;
    if (widget.pesanan != null) {
      _kirim(text);
      return;
    }
    setState(() => _messages.add(ChatMessage(text, fromMe: true)));
    _input.clear();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _input.dispose();
    _gulir.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shift = context.topShift;
    return Scaffold(
      backgroundColor: AppColors.chatBackground,
      body: Column(
        children: [
          SizedBox(
            height: 235 + shift,
            child: Stack(
              children: [
                At(0, 134 + shift, w: 402, h: 101, grow: 1, child: _ProductStrip(widget.pesanan?.pangan ?? DummyData.rotiEnak)),
                At(0, 54 + shift, w: 402, h: 80, grow: 1, child: _header()),
                const Positioned(left: 0, right: 0, top: 0, child: StatusStrip()),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              controller: _gulir,
              padding: const EdgeInsets.fromLTRB(17, 11, 15, 20),
              children: [
                for (final m in _messages)
                  Padding(padding: EdgeInsets.fromLTRB(5, m.gap, 2, 0), child: _Bubble(message: m)),
                if (_ended)
                  Padding(
                    padding: EdgeInsets.only(top: widget.dividerGap),
                    child: const DividerLabel('Sesi Pesan Berakhir'),
                  ),
              ],
            ),
          ),
          if (!_ended || (widget.keepInput && widget.pesanan == null)) ChatInputBar(
              controller: _input,
              onSend: _send,
              onAttach: widget.pesanan == null ? null : () => beriPesan(context, 'Kirim foto di pesan belum tersedia'),
            ),
        ],
      ),
    );
  }

  Widget _header() => DecoratedBox(
        decoration: BoxDecoration(color: AppColors.background, boxShadow: AppShadows.soft),
        child: Stack(
          children: [
            const At(20, 20, child: BackPill()),
            At(96, 10, w: 53, h: 60, child: Image.asset(widget.avatar, fit: BoxFit.contain)),
            Positioned(
              left: 149,
              top: 0,
              bottom: 0,
              width: context.fluid(180),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(widget.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.bold(18, AppColors.black)),
              ),
            ),
            if (widget.onCall != null)
              At(343, 14, pin: 1, child: ContactAction(icon: AppIcons.call, label: 'Telp', onTap: widget.onCall!)),
          ],
        ),
      );
}

class _ProductStrip extends StatelessWidget {
  const _ProductStrip(this.pangan);

  final Pangan pangan;

  @override
  Widget build(BuildContext context) => ColoredBox(
        color: AppColors.background,
        child: Stack(
          children: [
            At(21, 11, child: FoodPhoto(pangan.foto, slot: PhotoSlot.thumb)),
            At(118, 28,
                w: 190,
                grow: 1,
                child: Text(pangan.nama, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.bold(18, AppColors.black))),
            At(118, 55, child: Text(pangan.beratLengkap.replaceFirst('gram', ' gram'), style: AppText.light(12, AppColors.black))),
            At(316, 37,
                pin: 1,
                child: GestureDetector(
                  onTap: () => context.pop(),
                  child: Container(
                    width: 64,
                    height: 28,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(border: Border.all(), borderRadius: BorderRadius.circular(6)),
                    child: Text('Rincian', style: AppText.light(12, AppColors.black)),
                  ),
                )),
          ],
        ),
      );
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final me = message.fromMe;
    if (message.photo != null) {
      return Align(
        alignment: Alignment.centerLeft,
        child: DecoratedBox(
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(24), boxShadow: AppShadows.cover),
          child: FoodPhoto(message.photo!, slot: PhotoSlot.chat, radius: 24),
        ),
      );
    }
    return Align(
      alignment: me ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 260),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: me ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(12),
            topRight: const Radius.circular(12),
            bottomLeft: Radius.circular(me ? 12 : 0),
            bottomRight: Radius.circular(me ? 0 : 12),
          ),
        ),
        child: Text(message.text, style: AppText.book(14, me ? AppColors.primaryLight : AppColors.black)),
      ),
    );
  }
}

/// Kolom ketik pesan di bawah layar (tinggi 94).
class ChatInputBar extends StatelessWidget {
  const ChatInputBar({super.key, required this.controller, required this.onSend, this.onAttach});

  final TextEditingController controller;
  final VoidCallback onSend;
  final VoidCallback? onAttach;

  @override
  Widget build(BuildContext context) => BottomPanel(
        height: 94,
        child: Stack(
          children: [
            At(22, 24,
                child: Semantics(
                  button: true,
                  label: 'Lampirkan foto',
                  child: GestureDetector(
                  onTap: onAttach,
                  child: Container(
                    width: 47,
                    height: 42,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(100),
                      border: Border.all(color: AppColors.text),
                    ),
                    child: const SempatIcon(AppIcons.add, color: AppColors.text),
                  ),
                ))),
            At(85, 25, child: AppField(hint: 'Masukkan Pesan', width: 240, height: 41, controller: controller)),
            At(341, 24,
                pin: 1,
                child: Semantics(
                  button: true,
                  label: 'Kirim',
                  child: GestureDetector(
                  onTap: onSend,
                  child: Container(
                    width: 47,
                    height: 42,
                    alignment: Alignment.center,
                    decoration:
                        BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(100)),
                    child: const SempatIcon(AppIcons.send, size: 27, color: AppColors.background),
                  ),
                ))),
          ],
        ),
      );
}
