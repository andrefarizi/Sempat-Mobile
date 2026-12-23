import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../utils/constants.dart';

/// Menjaga ukuran teks, gambar, dan tombol tetap sama di semua ponsel.
///
/// Ukuran Figma dikecilkan dengan [AppConstants.uiScale]. Sisa lebar layar
/// tidak memperbesar UI, tetapi menjadi ruang tambahan yang diisi kartu dan
/// kolom (lihat `extraWidth`). Ponsel yang sangat sempit dikecilkan lagi
/// supaya frame 402 tetap muat.
class DesignScale extends StatelessWidget {
  const DesignScale({super.key, required this.child});

  final Widget child;

  /// Di tablet, aplikasi tampil di tengah dengan lebar maksimum ini.
  static const double _maxWidth = 480;

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final width = math.min(mq.size.width, _maxWidth);
    if (width == 0 || mq.size.height == 0) return const SizedBox.shrink();
    final scale = math.min(width / AppConstants.designWidth, AppConstants.uiScale);
    final size = Size(width / scale, mq.size.height / scale);

    return ColoredBox(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Center(
        child: SizedBox(
          width: width,
          height: mq.size.height,
          child: FittedBox(
            fit: BoxFit.fill,
            child: SizedBox.fromSize(
              size: size,
              child: MediaQuery(
                data: mq.copyWith(
                  size: size,
                  padding: mq.padding / scale,
                  viewPadding: mq.viewPadding / scale,
                  viewInsets: mq.viewInsets / scale,
                  textScaler: TextScaler.noScaling,
                ),
                child: ClipRect(child: child),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
