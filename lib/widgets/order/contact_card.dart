import 'package:flutter/material.dart';

import '../../themes/app_colors.dart';
import '../../themes/app_text_styles.dart';
import '../../utils/app_assets.dart';
import '../common/at.dart';
import '../common/sempat_icon.dart';

/// Baris orang di kartu informasi: avatar, nama, tombol Pesan dan Telp.
/// Dipakai sebagai anak langsung [Stack].
class PersonTile extends StatelessWidget {
  const PersonTile({
    super.key,
    required this.top,
    required this.avatar,
    required this.label,
    required this.name,
    this.subtitle,
    this.textDy = 8,
    this.actionDy = 7,
    this.nameWidth = 160,
    this.onChat,
    this.onCall,
  });

  final double top;
  final String avatar;
  final String label;
  final String name;
  final String? subtitle;
  final double textDy;
  final double actionDy;
  final double nameWidth;
  final VoidCallback? onChat;
  final VoidCallback? onCall;

  @override
  Widget build(BuildContext context) => Positioned(
        left: 14,
        right: 0,
        top: top - 10,
        height: 90,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            At(0, 10, w: 53, h: 60, child: Image.asset(avatar, fit: BoxFit.contain)),
            At(53, 10 + textDy, child: Text(label, style: AppText.light(12, AppColors.black))),
            At(53, 28 + textDy, w: nameWidth, grow: 1, child: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.bold(18, AppColors.black))),
            if (subtitle != null)
              At(53, 55 + textDy, child: Text(subtitle!, style: AppText.bold(12, AppColors.secondary))),
            if (onChat != null)
              At(onCall == null ? 295 : 247, 10 + actionDy,
                  pin: 1,
                  child: ContactAction(icon: AppIcons.chat, label: 'Pesan', onTap: onChat!)),
            if (onCall != null)
              At(295, 10 + actionDy, pin: 1, child: ContactAction(icon: AppIcons.call, label: 'Telp', onTap: onCall!)),
          ],
        ),
      );
}

/// Ikon Pesan / Telp dengan label di bawahnya (39x47).
class ContactAction extends StatelessWidget {
  const ContactAction({super.key, required this.icon, required this.label, required this.onTap});

  final String icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: 39,
          height: 47,
          child: Stack(
            children: [
              icon == AppIcons.chat
                  ? const At(5, 0, child: SempatIcon(AppIcons.chat, size: 30, color: AppColors.primary))
                  : const At(8, 5, child: SempatIcon(AppIcons.call, color: AppColors.primary)),
              At(0, 29,
                  w: 39,
                  child: Text(label, textAlign: TextAlign.center, softWrap: false, style: AppText.light(12, AppColors.black))),
            ],
          ),
        ),
      );
}

/// Baris alamat dengan ikon lokasi.
class AddressTile extends StatelessWidget {
  const AddressTile({super.key, required this.top, required this.label, required this.address, this.iconDy = 16});

  final double top;
  final String label;
  final String address;
  final double iconDy;

  @override
  Widget build(BuildContext context) => _DetailTile(
        top: top,
        iconDy: iconDy,
        icon: const SempatIcon(AppIcons.location, size: 41, color: AppColors.primary),
        textLeft: 54,
        label: label,
        value: address,
      );
}

/// Baris cara pengantaran pangan.
class DeliveryTile extends StatelessWidget {
  const DeliveryTile({super.key, required this.top, required this.value, required this.image});

  final double top;
  final String value;
  final String image;

  @override
  Widget build(BuildContext context) => _DetailTile(
        top: top,
        iconDy: -6,
        icon: Image.asset(image, width: 55, height: 57, fit: BoxFit.contain),
        textLeft: 57,
        label: 'Pengantaran Pangan',
        value: value,
      );
}

/// Baris metode pembayaran.
class PaymentTile extends StatelessWidget {
  const PaymentTile({super.key, required this.top, this.left = 14, this.value = 'Tunai'});

  final double top;
  final double left;
  final String value;

  @override
  Widget build(BuildContext context) => _DetailTile(
        top: top,
        left: left,
        iconDy: -3,
        icon: const SempatIcon(AppIcons.cash, size: 50, gradient: AppColors.headerGradient),
        textLeft: 54,
        label: 'Metode Pembayaran ',
        value: value,
      );
}

class _DetailTile extends StatelessWidget {
  const _DetailTile({
    required this.top,
    required this.iconDy,
    required this.icon,
    required this.textLeft,
    required this.label,
    required this.value,
    this.left = 14,
  });

  final double top;
  final double left;
  final double iconDy;
  final Widget icon;
  final double textLeft;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Positioned(
        left: left,
        right: 0,
        top: top - 10,
        height: 90,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            At(0, 10 + iconDy, child: icon),
            At(textLeft, 10, child: Text(label, style: AppText.light(12, AppColors.black))),
            At(textLeft, 28, w: 236, grow: 1, child: Text(value, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppText.bold(value.length > 40 ? 14 : 18, AppColors.black))),
          ],
        ),
      );
}
