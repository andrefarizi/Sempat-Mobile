import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../models/user_role.dart';
import '../../themes/app_colors.dart';
import '../../themes/app_shadows.dart';
import '../../themes/app_text_styles.dart';
import '../../utils/app_assets.dart';
import '../../utils/extensions.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/at.dart';
import '../../widgets/common/sempat_page.dart';
import 'daftar_akun_screen.dart';

/// Pemilihan peran Penjual / Pembeli sebelum mendaftar.
class PilihPeranScreen extends StatefulWidget {
  const PilihPeranScreen({super.key, this.initialRole});

  final UserRole? initialRole;

  @override
  State<PilihPeranScreen> createState() => _PilihPeranScreenState();
}

class _PilihPeranScreenState extends State<PilihPeranScreen> {
  late UserRole? _role = widget.initialRole;

  @override
  Widget build(BuildContext context) {
    // Ponsel tinggi: jarak antarbagian ikut bertambah agar tidak kosong di bawah.
    final room = math.max(0.0, context.heightDelta);
    return SempatPage(
        headerHeight: 100,
        child: SizedBox(
          height: 700 + room * .5,
          child: Stack(
            children: [
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                child: Text('Daftar', textAlign: TextAlign.center, style: AppText.display(32)),
              ),
              At(58, 54 + room * .1, pin: .5, w: 284, h: 186, child: Image.asset(AppAssets.pilihPeran, fit: BoxFit.contain)),
              Positioned(
                left: 0,
                right: 0,
                top: 269 + room * .2,
                child: Text('Pilih Peranmu',
                    textAlign: TextAlign.center, style: AppText.display(32, AppColors.primary)),
              ),
              At(52, 317 + room * .2,
                  pin: .5,
                  w: 296,
                  child: Text('Tentukan cara kamu menggunakan SEMPAT',
                      textAlign: TextAlign.center, style: AppText.bold(16, AppColors.textMuted))),
              At(17, 400 + room * .35,
                  child: _RoleCard(
                    role: UserRole.penjual,
                    description: 'Jual atau salurkan pangan surplusmu',
                    image: AppAssets.rolePenjual,
                    imageRect: const Rect.fromLTWH(7, 66, 139, 119),
                    selected: _role == UserRole.penjual,
                    onTap: () => setState(() => _role = UserRole.penjual),
                  )),
              At(210, 400 + room * .35,
                  pin: .5,
                  child: _RoleCard(
                    role: UserRole.pembeli,
                    description: 'Temukan pangan surplus di sekitarmu',
                    image: AppAssets.rolePembeli,
                    imageRect: const Rect.fromLTWH(32, 73, 123, 112),
                    selected: _role == UserRole.pembeli,
                    onTap: () => setState(() => _role = UserRole.pembeli),
                  )),
              At(17, 627 + room * .5,
                  w: 367,
                  grow: 1,
                  child: AppButton(
                    'Lanjutkan',
                    onTap: _role == null ? null : () => context.push(DaftarAkunScreen(role: _role!)),
                  )),
            ],
          ),
        ),
      );
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.role,
    required this.description,
    required this.image,
    required this.imageRect,
    required this.selected,
    required this.onTap,
  });

  final UserRole role;
  final String description;
  final String image;
  final Rect imageRect;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.cream : AppColors.primaryDeep;
    final align = role == UserRole.penjual ? TextAlign.right : TextAlign.left;
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: context.fluid(174, .5),
          height: 185,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : AppColors.primaryLight,
            borderRadius: BorderRadius.circular(24),
            boxShadow: AppShadows.soft,
          ),
          foregroundDecoration: selected
              ? BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.primaryDeep, width: 2),
                )
              : null,
          child: Stack(
            children: [
              Positioned.fromRect(rect: imageRect.translate(role == UserRole.pembeli ? context.extraWidth / 2 : 0, 0), child: Image.asset(image, fit: BoxFit.fill)),
              At(12, 8, w: 150, grow: .5, child: Text(role.label, textAlign: align, style: AppText.display(24, color))),
              At(12, 44,
                  w: 150, grow: .5,
                  child: Text(description,
                      textAlign: align, style: selected ? AppText.bold(12, color) : AppText.light(12, color))),
            ],
          ),
        ),
      ),
    );
  }
}
