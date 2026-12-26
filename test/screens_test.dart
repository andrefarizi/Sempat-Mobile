import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sempat/themes/app_theme.dart';
import 'package:sempat/widgets/common/design_scale.dart';

import 'screen_catalog.dart';
import 'test_fonts.dart';

/// Ukuran layar (dp) yang diuji: nama, ukuran, tinggi status bar.
const _devices = [
  ('ponsel sangat kecil', Size(320, 568), 20.0),
  ('ponsel kecil', Size(360, 640), 24.0),
  ('ponsel umum', Size(360, 800), 24.0),
  ('Pixel 8', Size(411.4, 914.3), 50.0),
  ('ponsel besar', Size(430, 932), 59.0),
  ('tablet', Size(800, 1280), 24.0),
];

/// Setiap frame Figma harus tampil di semua ukuran layar tanpa error atau overflow.
void main() {
  setUpAll(loadAppFonts);

  for (final ((name, size, top), frame) in [
    for (final device in _devices)
      for (final frame in frameCatalog) (device, frame),
  ]) {
    testWidgets('$name: frame ${frame.id} tampil tanpa error', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      tester.view.padding = FakeViewPadding(top: top, bottom: 24);
      addTearDown(tester.view.reset);

      await tester.pumpWidget(MaterialApp(
        theme: AppTheme.lightTheme,
        builder: (_, child) => DesignScale(child: child!),
        home: Material(child: frame.build()),
      ));
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull);

      // Lepas layar lalu habiskan timer yang masih berjalan.
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
    });
  }
}
