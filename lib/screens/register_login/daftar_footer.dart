import 'package:flutter/material.dart';

import '../../models/user_role.dart';
import '../../routes/app_routes.dart';
import '../../services/session_service.dart';
import '../../themes/app_colors.dart';
import '../../themes/app_text_styles.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/at.dart';
import '../../widgets/common/select_box.dart';
import '../../widgets/common/sempat_page.dart';
import 'auth_popups.dart';
import '../../services/sempat_api.dart';
import '../../widgets/popup/app_popup.dart';

/// Panel bawah pendaftaran tahap 2: tombol utama + persetujuan ketentuan.
class DaftarFooter extends StatefulWidget {
  const DaftarFooter({super.key, required this.label, required this.role, required this.data});

  final String label;
  final UserRole role;

  /// Data pendaftaran lengkap, atau null (sesudah memberi tahu pengguna) bila belum benar.
  final Json? Function() data;

  @override
  State<DaftarFooter> createState() => _DaftarFooterState();
}

class _DaftarFooterState extends State<DaftarFooter> {
  bool _agreed = true;

  Future<void> _submit() async {
    final data = widget.data();
    if (data == null || !await AuthPopups.konfirmasiData(context) || !mounted) return;
    SessionService.role = widget.role;
    final berhasil = await kirimAksi(
      context,
      loading: const LoadingPopup(title: 'Membuat Akun...'),
      wait: Duration.zero,
      aksi: (api) async => SessionService.simpan(await api.daftar({'peran': widget.role.name, ...data})),
    );
    if (!berhasil || !mounted) return;
    await AuthPopups.berhasilDaftar(context);
    if (!mounted) return;
    await Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.homeOf(widget.role), (_) => false);
  }

  @override
  Widget build(BuildContext context) => BottomPanel(
        child: Stack(
          children: [
            At(20, 19, w: 362, grow: 1, child: AppButton(widget.label, onTap: _agreed ? _submit : null)),
            At(42, 88,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => setState(() => _agreed = !_agreed),
                  child: SelectBox(selected: _agreed, radius: 4, size: 18, border: AppColors.secondary),
                )),
            At(
              78,
              79,
              w: 286,
              grow: 1,
              child: Text.rich(
                TextSpan(
                  text: 'Dengan ini saya menyetujui ',
                  style: AppText.light(12, AppColors.black),
                  children: [
                    TextSpan(
                      text: 'segala peraturan dan ketentuan SEMPAT',
                      style: AppText.light(12, AppColors.primary),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
}
