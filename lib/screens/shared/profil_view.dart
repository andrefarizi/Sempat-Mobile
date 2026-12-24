import 'package:flutter/material.dart';

import '../../routes/app_routes.dart';
import '../../themes/app_colors.dart';
import '../../themes/app_text_styles.dart';
import '../../utils/app_assets.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/at.dart';
import '../../widgets/common/sempat_icon.dart';
import '../../widgets/common/sempat_page.dart';
import '../../widgets/map/map_widgets.dart';
import '../../widgets/order/info_card.dart';
import '../../widgets/popup/account_popups.dart';
import '../../widgets/popup/app_popup.dart';
import '../../services/session_service.dart';
import '../../utils/validasi.dart';
import '../../widgets/common/data_view.dart';
import '../../widgets/popup/form_popup.dart';

/// Isi halaman Profil yang sama untuk penjual dan pembeli.
class ProfilView extends StatefulWidget {
  const ProfilView({
    super.key,
    required this.avatar,
    required this.avatarTop,
    required this.avatarSize,
    required this.addressTitle,
    required this.address,
    required this.onChangeAddress,
  });

  final String avatar;
  final double avatarTop;
  final Size avatarSize;
  final String addressTitle;
  /// Alamat contoh, diganti alamat akun bila sudah masuk.
  final String address;
  final Future<void> Function() onChangeAddress;

  @override
  State<ProfilView> createState() => _ProfilViewState();
}

class _ProfilViewState extends State<ProfilView> {

  static const _menu = [
    (AppIcons.profile, 'Nama Pengguna'),
    (AppIcons.call, 'Nomor Handphone'),
    (AppIcons.password, 'Kata Sandi'),
  ];

  Future<void> _ubah(int i) async {
    final akun = SessionService.pengguna;
    if (akun == null) return;
    if (i == 1) return beriPesan(context, 'Nomormu +${akun.noHp}. Mengganti nomor belum tersedia.');
    final nilai = await showSempatPopup<List<String>>(
      context,
      i == 0
          ? FormPopup(
              judul: 'Ubah Nama',
              isian: [(label: 'Nama Pengguna', hint: 'Masukkan nama', awal: akun.nama, rahasia: false)],
              periksa: (n) => Validasi.wajib(n[0], 'Nama'),
            )
          : FormPopup(
              judul: 'Ubah Kata Sandi',
              isian: const [
                (label: 'Kata Sandi Lama', hint: 'Masukkan kata sandi lama', awal: '', rahasia: true),
                (label: 'Kata Sandi Baru', hint: 'Minimal 8 karakter', awal: '', rahasia: true),
                (label: 'Ulangi Kata Sandi Baru', hint: 'Masukkan sekali lagi', awal: '', rahasia: true),
              ],
              periksa: (n) =>
                  Validasi.wajib(n[0], 'Kata sandi lama') ?? Validasi.sandi(n[1]) ?? Validasi.ulangSandi(n[2], n[1]),
            ),
    );
    if (nilai == null || !mounted) return;
    final berhasil = await kirimAksi(
      context,
      loading: const LoadingPopup(title: 'Menyimpan...'),
      aksi: (api) async => i == 0
          ? await SessionService.perbarui(await api.ubahNama(nilai[0].trim()))
          : await api.ubahSandi(nilai[0], nilai[1]),
    );
    if (!berhasil || !mounted) return;
    setState(() {});
    beriPesan(context, i == 0 ? 'Nama berhasil diubah' : 'Kata sandi berhasil diubah');
  }

  Future<void> _ubahAlamat() async {
    await widget.onChangeAddress();
    if (mounted) setState(() {});
  }

  Future<void> _logout(BuildContext context) async {
    if (!await confirmPopup(context, AccountPopups.keluarAkun)) return;
    await SessionService.keluar();
    if (context.mounted) {
      await Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.onboarding, (_) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final akun = SessionService.pengguna;
    return SempatPage(
        showBack: false,
        headerHeight: 54,
        headerColor: AppColors.statusBar,
        bottomSpace: 130,
        child: SizedBox(
          height: 901,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: 0,
                right: 0,
                top: 6,
                child: Text('Profil', textAlign: TextAlign.center, style: AppText.display(24)),
              ),
              Positioned(
                left: 0,
                right: 0,
                top: widget.avatarTop - 54,
                child: Center(
                  child: SizedBox.fromSize(size: widget.avatarSize, child: Image.asset(widget.avatar, fit: BoxFit.contain)),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                top: 165,
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Text(akun?.nama ?? 'Nama Pengguna',
                          maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.bold(20, AppColors.primaryDark)),
                    ),
                    Text(akun == null ? 'Pedagang Pangan' : akun.kategoriUsaha ?? 'Pembeli', style: AppText.bold(16, AppColors.secondary)),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SempatIcon(AppIcons.location, size: 16, color: AppColors.textStrong),
                        const SizedBox(width: 6),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 300),
                          child: Text(akun?.alamat?.kota ?? 'Medan, Sumatera Utara',
                              maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.light(12)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              At(16, 286, child: Text('Informasi Pengguna', style: AppText.bold(18, AppColors.black))),
              At(16, 319, child: _userInfo()),
              At(16, 553, child: Text(widget.addressTitle, style: AppText.bold(18, AppColors.black))),
              At(16, 586,
                  child: AddressMapBox(
                    width: 366,
                    height: 228,
                    label: 'Alamat Saya',
                    pinTop: 40,
                    titik: akun?.alamat,
                    footer: At(0, 118, w: 366, h: 110, grow: 1, child: _addressFooter()),
                  )),
              At(20, 847,
                  w: 362,
                  grow: 1,
                  child: AppButton('Log Out', style: AppButtonStyle.danger, onTap: () => _logout(context))),
            ],
          ),
        ),
      );
  }

  Widget _userInfo() => SectionCard(
        width: 366,
        height: 201,
        children: [
          for (final (i, (icon, label)) in _menu.indexed)
            At(
              0,
              67.0 * i,
              w: 366,
              grow: 1,
              h: 67,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _ubah(i),
                child: Container(
                padding: const EdgeInsets.only(left: 16),
                decoration: i == _menu.length - 1
                    ? null
                    : const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.field))),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(color: AppColors.badge, shape: BoxShape.circle),
                      child: SempatIcon(icon, color: AppColors.primaryDark),
                    ),
                    const SizedBox(width: 9),
                    Text(label, style: AppText.bold(14)),
                  ],
                ),
              ),
              ),
            ),
        ],
      );

  Widget _addressFooter() => ColoredBox(
        color: AppColors.background,
        child: Stack(
          children: [
            const At(27, 11, child: SempatIcon(AppIcons.location, size: 30, color: AppColors.primary)),
            At(73, 17, w: 280, grow: 1, child: Text(SessionService.pengguna?.alamat?.lengkap ?? widget.address,
                    maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.light(12))),
            At(117, 50, pin: .5, child: AppButton.small('Ubah Alamat', width: 129, onTap: _ubahAlamat)),
          ],
        ),
      );
}
