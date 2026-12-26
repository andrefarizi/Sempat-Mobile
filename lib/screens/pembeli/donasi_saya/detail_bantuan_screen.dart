import 'package:flutter/material.dart';

import '../../../services/session_service.dart';
import '../../../utils/extensions.dart';
import '../../../widgets/popup/app_popup.dart';
import '../pembeli_main_screen.dart';
import '../pembeli_popups.dart';
import '../pesanan_detail_view.dart';
import '../../../models/pesanan.dart';

/// Detail bantuan pangan yang diterima, dari disiapkan sampai selesai.
class DetailBantuanScreen extends StatefulWidget {
  const DetailBantuanScreen({super.key, required this.stage, this.pesanan});

  final PesananStage stage;

  /// Pesanan dari server; null pada mode contoh.
  final Pesanan? pesanan;

  @override
  State<DetailBantuanScreen> createState() => _DetailBantuanScreenState();
}

class _DetailBantuanScreenState extends State<DetailBantuanScreen> {
  late PesananStage _stage = widget.stage;

  Future<void> _refresh() async {
    await showStatusUpdate(
      context,
      loading: const LoadingPopup(title: 'Memperbarui Status Bantuan'),
      result: const StatusPopup(title: 'Status Bantuan Diperbarui!'),
      aksi: (_) async {},
    );
    if (mounted) setState(() => _stage = PesananStage.values[_stage.index + 1]);
  }

  Future<void> _confirm([Pesanan? p]) async {
    if (!await confirmPopup(context, PembeliPopups.bantuanDiterima) || !mounted) return;
    final berhasil = await kirimAksi(context, wait: Duration.zero, aksi: (api) => api.selesaikanPesanan(p!.id));
    if (!berhasil || !mounted) return;
    SessionService.bantuan = StatusBantuan.belumAda;
    await confirmPopup(context, PembeliPopups.bantuanSelesai);
    if (mounted) {
      await context.resetTo(const PembeliMainScreen(initialIndex: 2, bantuanTab: true, selesai: true));
    }
  }

  @override
  Widget build(BuildContext context) => widget.pesanan != null
      ? PesananLangsungView(awal: widget.pesanan!, onConfirm: _confirm)
      : PesananDetailView(stage: _stage, bantuan: true, onRefresh: _refresh, onConfirm: _confirm);
}
