import 'package:flutter/material.dart';

import '../../utils/extensions.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/at.dart';
import 'camera_screen.dart';

/// Pratinjau foto. Mengembalikan true bila foto dipakai.
class PhotoPreviewScreen extends StatelessWidget {
  const PhotoPreviewScreen({super.key, required this.photo});

  final String photo;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Stack(
          children: [
            Positioned.fill(child: PhotoScene(photo: photo)),
            At(21, 66 + context.topShift,
                child: const PhotoHint(text: 'Pastikan foto yang kamu ambil terlihat jelas', center: true)),
            Positioned(
              left: 13,
              right: 12,
              bottom: 44 + context.bottomExtra,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  AppButton('Ambil Ulang',
                      width: context.fluid(179, .5), style: AppButtonStyle.secondary, onTap: () => context.pop(false)),
                  AppButton('Lanjutkan', width: context.fluid(179, .5), onTap: () => context.pop(true)),
                ],
              ),
            ),
          ],
        ),
      );
}
