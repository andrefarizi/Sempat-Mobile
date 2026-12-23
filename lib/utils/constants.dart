import 'dart:io';

class AppConstants {
  static const String appName = 'SemPat';

  /// Lebar frame Figma, acuan seluruh ukuran layar.
  static const double designWidth = 402;
  static const double designHeight = 874;

  /// Ukuran UI terhadap Figma. Kecilkan nilai ini bila semua elemen terasa besar.
  static const double uiScale = .88;
  static const double pagePadding = 20;

  /// Alamat server. `10.0.2.2` adalah laptop dilihat dari emulator Android.
  ///
  /// Ponsel asli atau server online: `flutter run --dart-define=API_URL=http://192.168.1.5:4000`.
  static final String apiUrl = const String.fromEnvironment('API_URL').isNotEmpty
      ? const String.fromEnvironment('API_URL')
      : (Platform.isAndroid ? 'http://10.0.2.2:4000' : 'http://localhost:4000');
}
