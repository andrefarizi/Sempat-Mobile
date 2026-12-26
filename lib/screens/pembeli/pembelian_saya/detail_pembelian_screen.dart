import 'package:flutter/material.dart';

import '../../../utils/extensions.dart';
import '../../../widgets/popup/app_popup.dart';
import '../pembeli_main_screen.dart';
import '../pembeli_popups.dart';
import '../pesanan_detail_view.dart';
import '../../../models/pesanan.dart';

/// Detail transaksi pembelian, dari disiapkan sampai selesai.
class DetailPembelianScreen extends StatefulWidget {
  const DetailPembelianScreen({super.key, required this.stage, this.pesanan});

  final PesananStage stage;

  /// Pesanan dari server; null pada mode contoh.
  final Pesanan? pesanan;

  @override
  State<DetailPembelianScreen> createState() => _DetailPembelianScreenState();
}

class _DetailPembelianScreenState extends State<DetailPembelianScreen> {
  late PesananStage _stage = widget.stage;

  Future<void> _refresh() async {
    await showStatusUpdate(
      context,
      loading: const LoadingPopup(title: 'Memperbarui Status Pesanan'),
      result: const StatusPopup(title: 'Status Pesanan Diperbarui!'),
      aksi: (_) async {},
    );
    if (mounted) setState(() => _stage = PesananStage.values[_stage.index + 1]);
  }

  Future<void> _confirm([Pesanan? p]) async {
    if (!await confirmPopup(context, PembeliPopups.pesananDiterima) || !mounted) return;
    final berhasil = await kirimAksi(context, wait: Duration.zero, aksi: (api) => api.selesaikanPesanan(p!.id));
    if (!berhasil || !mounted) return;
    await confirmPopup(context, PembeliPopups.pesananSelesai);
    if (mounted) await context.resetTo(const PembeliMainScreen(initialIndex: 2, selesai: true));
  }

  @override
  Widget build(BuildContext context) => widget.pesanan != null
      ? PesananLangsungView(awal: widget.pesanan!, onConfirm: _confirm)
      : PesananDetailView(stage: _stage, bantuan: false, onRefresh: _refresh, onConfirm: _confirm);
}
