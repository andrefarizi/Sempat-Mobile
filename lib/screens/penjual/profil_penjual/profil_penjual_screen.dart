import 'package:flutter/material.dart';

import '../../../models/dummy_data.dart';
import '../../../utils/app_assets.dart';
import '../../../utils/extensions.dart';
import '../../shared/pilih_alamat_screen.dart';
import '../../shared/profil_view.dart';
import '../penjual_popups.dart';
import '../../../models/pengguna.dart';
import '../../../services/session_service.dart';
import '../../../widgets/popup/app_popup.dart';

/// Tab Profil penjual.
class ProfilPenjualScreen extends StatelessWidget {
  const ProfilPenjualScreen({super.key});

  Future<void> _changeAddress(BuildContext context) async {
    if (!await PenjualPopups.confirm(context, PenjualPopups.gantiAlamat) || !context.mounted) return;
    final baru = await context.push<Alamat>(
        PilihAlamatScreen(mode: PilihAlamatMode.usaha, awal: SessionService.pengguna?.alamat));
    if (baru == null || !context.mounted) return;
    await kirimAksi(
      context,
      loading: const LoadingPopup(title: 'Menyimpan Alamat...'),
      wait: Duration.zero,
      aksi: simpanAlamat(baru),
    );
  }

  @override
  Widget build(BuildContext context) => ProfilView(
        avatar: AppAssets.avatarToko,
        avatarTop: 86,
        avatarSize: const Size(133, 133),
        addressTitle: 'Alamat Usaha',
        address: DummyData.alamatUsaha,
        onChangeAddress: () => _changeAddress(context),
      );
}
