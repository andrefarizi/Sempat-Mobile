import 'package:flutter/services.dart';

/// Memuat font aplikasi agar ukuran teks pada tes sama seperti di perangkat.
Future<void> loadAppFonts() async {
  const fonts = {
    'SempatBody': ['HankenGrotesk-Light', 'HankenGrotesk-Regular', 'HankenGrotesk-Bold'],
    'SempatDisplay': ['ArchivoSemiExpanded-ExtraBold'],
    'Poppins': ['Poppins-Light', 'Poppins-Regular', 'Poppins-SemiBold'],
  };
  for (final MapEntry(key: family, value: files) in fonts.entries) {
    final loader = FontLoader(family);
    for (final file in files) {
      loader.addFont(rootBundle.load('assets/fonts/$file.ttf'));
    }
    await loader.load();
  }
}
