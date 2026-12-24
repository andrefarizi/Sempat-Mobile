import 'package:flutter/material.dart';

import '../../models/user_role.dart';
import '../../routes/app_routes.dart';
import '../../themes/app_colors.dart';
import '../../themes/app_text_styles.dart';
import '../../utils/extensions.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/app_field.dart';
import '../../widgets/common/sempat_page.dart';
import 'auth_footer.dart';
import 'auth_popups.dart';
import 'daftar_header.dart';
import 'daftar_pembeli_screen.dart';
import 'daftar_penjual_screen.dart';
import '../../utils/validasi.dart';
import '../../widgets/common/data_view.dart';

/// Pendaftaran tahap 1: data akun untuk penjual maupun pembeli.
class DaftarAkunScreen extends StatefulWidget {
  const DaftarAkunScreen({super.key, required this.role});

  final UserRole role;

  @override
  State<DaftarAkunScreen> createState() => _DaftarAkunScreenState();
}

class _DaftarAkunScreenState extends State<DaftarAkunScreen> {
  final _nama = TextEditingController();
  final _noHp = TextEditingController();
  final _sandi = TextEditingController();
  final _ulang = TextEditingController();

  UserRole get role => widget.role;

  @override
  void dispose() {
    for (final c in [_nama, _noHp, _sandi, _ulang]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _cancel(BuildContext context) async {
    if (await AuthPopups.batalkanPendaftaran(context) && context.mounted) context.pop();
  }

  void _lanjut() {
    final salah = Validasi.wajib(_nama.text, 'Nama') ??
        Validasi.noHp(_noHp.text) ??
        Validasi.sandi(_sandi.text) ??
        Validasi.ulangSandi(_ulang.text, _sandi.text);
    if (salah != null) return beriPesan(context, salah);
    final akun = {'nama': _nama.text.trim(), 'noHp': _noHp.text, 'kataSandi': _sandi.text};
    context.push(role == UserRole.penjual ? DaftarPenjualScreen(akun: akun) : DaftarPembeliScreen(akun: akun));
  }

  @override
  Widget build(BuildContext context) {
    final penjual = role == UserRole.penjual;
    return SempatPage(
      title: 'Daftar ${role.label}',
      onBack: () => _cancel(context),
      headerHeight: 168,
      headerChildren: daftarHeaderChildren(step: 1),
      bottomSpace: 160,
      bottomBar: AuthFooter(
        label: 'Lanjutkan',
        style: AppButtonStyle.secondary,
        onTap: _lanjut,
        question: 'Sudah Punya Akun?',
        linkLabel: 'Masuk',
        onLink: () => Navigator.of(context).pushNamed(AppRoutes.masuk),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 2, 20, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Buat Akun SEMPAT', style: AppText.display(24)),
            SizedBox(
              width: 340,
              child: Text(
                penjual
                    ? 'Daftarkan akunmu untuk mulai\nmenyalurkan pangan surplus'
                    : 'Daftar untuk menemukan pangan surplus\ndi sekitarmu',
                style: AppText.bold(16, AppColors.textMuted),
              ),
            ),
            const SizedBox(height: 22),
            LabeledField(label: 'Nama', field: AppField(controller: _nama, hint: 'Masukkan Nama', maxLength: 60)),
            const SizedBox(height: 16),
            LabeledField(
              label: 'Nomor Handphone',
              field: AppField(controller: _noHp, hint: '', prefix: '+62', keyboardType: TextInputType.phone, maxLength: 16),
            ),
            const SizedBox(height: 16),
            LabeledField(
                label: 'Kata Sandi', field: AppField(controller: _sandi, hint: '**************', obscure: true, maxLength: 100)),
            const SizedBox(height: 16),
            LabeledField(
                label: 'Konfirmasi Kata Sandi',
                field: AppField(controller: _ulang, hint: '**************', obscure: true, maxLength: 100)),
          ],
        ),
      ),
    );
  }
}
