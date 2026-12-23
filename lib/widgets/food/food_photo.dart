import 'package:flutter/material.dart';

import '../../themes/app_colors.dart';
import '../../utils/app_assets.dart';
import '../common/foto.dart';

/// Ukuran bingkai foto pangan. [frame] adalah posisi gambar di dalam bingkai,
/// dan [zoom] adalah bagian foto roti utama yang tampil (crop dari Figma).
enum PhotoSlot {
  grid(Size(160, 135), Rect.fromLTWH(-30, -8, 220, 167), Rect.fromLTWH(-.056, .283, 1.129, .571)),
  activity(Size(155, 99), Rect.fromLTWH(-8, 0, 163, 109), Rect.fromLTWH(-.056, .283, 1.057, .470)),
  square(Size(110, 110), Rect.fromLTWH(-23, -11, 133, 141), Rect.fromLTWH(-.056, .283, 1.012, .715)),
  list(Size(110, 130), Rect.fromLTWH(-23, -11, 133, 141), Rect.fromLTWH(-.056, .283, 1.012, .715)),
  thumb(Size(80, 79), Rect.fromLTWH(-23, -4, 115, 87), Rect.fromLTWH(-.056, .283, 1.129, .571)),
  hero(Size(360, 280), Rect.fromLTWH(-7, -195, 367, 551), Rect.fromLTWH(0, 0, 1, 1)),
  result(Size(337, 202), Rect.fromLTWH(0, -187, 337, 507), Rect.fromLTWH(0, 0, 1, 1)),
  form(Size(362, 235), Rect.fromLTWH(0, -201, 362, 542), Rect.fromLTWH(0, 0, 1, 1)),
  chat(Size(113, 140), Rect.fromLTWH(-97, 0, 245, 140), Rect.fromLTWH(0, 0, 1, 1));

  const PhotoSlot(this.box, this.frame, this.zoom);

  final Size box;
  final Rect frame;
  final Rect zoom;
}

/// Foto pangan dengan crop yang sama persis dengan desain.
class FoodPhoto extends StatelessWidget {
  const FoodPhoto(this.foto, {super.key, required this.slot, this.radius = 6, this.width});

  /// Nama foto contoh, atau alamat/berkas foto asli.
  final String foto;
  final PhotoSlot slot;
  final double radius;

  /// Lebar bingkai bila lebih lebar dari [slot]; foto ikut diperbesar agar tetap penuh.
  final double? width;

  @override
  Widget build(BuildContext context) {
    if (foto.contains(RegExp(r'[/\\]'))) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: ColoredBox(
          color: AppColors.placeholder,
          child: SizedBox(width: width ?? slot.box.width, height: slot.box.height, child: Foto(foto)),
        ),
      );
    }
    final frame = slot.frame;
    final asset = AppAssets.pangan(foto);
    Rect rect = frame;
    var fit = BoxFit.cover;

    if (foto == 'roti_enak' && slot.zoom.width != 1) {
      final z = slot.zoom;
      final w = frame.width / z.width, h = frame.height / z.height;
      rect = Rect.fromLTWH(frame.left - z.left * w, frame.top - z.top * h, w, h);
      fit = BoxFit.fill;
    } else if (foto == 'ikan_nila') {
      // Crop khusus ikan nila: 147x121 dengan zoom .866 x 1.069.
      const w = 147 / .866, h = 121 / 1.069;
      rect = Rect.fromLTWH(-23 - .108 * w, -11 + .065 * h, w, h);
      fit = BoxFit.fill;
    } else if (foto == 'ayam_penyet' || foto == 'roti_reagan') {
      fit = BoxFit.contain;
    }

    final box = Size(width ?? slot.box.width, slot.box.height);
    final zoom = box.width / slot.box.width;
    rect = Rect.fromLTWH(
      rect.left * zoom,
      box.height / 2 + (rect.top - box.height / 2) * zoom,
      rect.width * zoom,
      rect.height * zoom,
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: ColoredBox(
        color: AppColors.placeholder,
        child: SizedBox.fromSize(
          size: box,
          child: Stack(
            clipBehavior: Clip.hardEdge,
            children: [Positioned.fromRect(rect: rect, child: Image.asset(asset, fit: fit))],
          ),
        ),
      ),
    );
  }
}
