import 'package:flutter/material.dart';

import '../../../models/dummy_data.dart';
import '../../../utils/app_assets.dart';
import '../../../utils/extensions.dart';
import '../../shared/profil_view.dart';
import '../homepage_chatbot/pilih_lokasi_screen.dart';

/// Tab Profil pembeli.
class ProfilPembeliScreen extends StatelessWidget {
  const ProfilPembeliScreen({super.key});

  @override
  Widget build(BuildContext context) => ProfilView(
        avatar: AppAssets.avatarUser,
        avatarTop: 86,
        avatarSize: const Size(118, 134),
        addressTitle: 'Alamat Saya',
        address: DummyData.alamatPembeli,
        onChangeAddress: () => context.push(const PilihLokasiScreen()),
      );
}
