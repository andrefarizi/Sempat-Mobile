/// Pemeriksaan isian. Mengembalikan pesan kesalahan, atau null bila benar.
abstract final class Validasi {
  static String? wajib(String nilai, String apa) => nilai.trim().isEmpty ? '$apa wajib diisi' : null;

  static String? noHp(String nilai) => RegExp(r'^8\d{7,11}$').hasMatch(nilai.replaceAll(RegExp(r'\D'), '').replaceFirst(RegExp('^(62|0)'), ''))
      ? null
      : 'Nomor handphone tidak valid';

  static String? sandi(String nilai) => nilai.length < 8 ? 'Kata sandi minimal 8 karakter' : null;

  static String? ulangSandi(String nilai, String sandi) => nilai == sandi ? null : 'Kata sandi tidak sama';

  /// "250", "1,5", atau "1.5" menjadi gram. Null bila bukan berat yang masuk akal.
  static int? gram(String nilai, {required bool kilogram}) {
    final angka = double.tryParse(nilai.trim().replaceAll(',', '.'));
    if (angka == null) return null;
    final gram = (angka * (kilogram ? 1000 : 1)).round();
    return gram >= 1 && gram <= 1000000 ? gram : null;
  }
}
