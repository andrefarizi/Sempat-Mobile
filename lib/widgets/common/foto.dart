import 'dart:io';

import 'package:flutter/material.dart';

import '../../themes/app_colors.dart';

/// Foto dari server (`http`), dari aplikasi (`assets/`), atau berkas di ponsel.
class Foto extends StatelessWidget {
  const Foto(this.sumber, {super.key, this.fit = BoxFit.cover, this.alignment = Alignment.center});

  final String sumber;
  final BoxFit fit;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) => Image(
        image: sumber.startsWith('http')
            ? NetworkImage(sumber)
            : (sumber.startsWith('assets/') ? AssetImage(sumber) : FileImage(File(sumber))) as ImageProvider,
        fit: fit,
        alignment: alignment,
        errorBuilder: (_, _, _) => const ColoredBox(
          color: AppColors.placeholder,
          child: Center(child: Icon(Icons.image_not_supported_outlined, color: AppColors.textMuted)),
        ),
      );
}
