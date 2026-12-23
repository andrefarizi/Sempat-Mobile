import 'user_role.dart';

/// Titik di peta beserta alamatnya.
class Alamat {
  const Alamat({this.id = 0, required this.alamat, this.detail = '', required this.lat, required this.lng, this.utama = false});

  factory Alamat.fromJson(Map<String, dynamic> j) => Alamat(
        id: j['id'] as int? ?? 0,
        alamat: j['alamat'] as String,
        detail: j['detail'] as String? ?? '',
        lat: (j['lat'] as num).toDouble(),
        lng: (j['lng'] as num).toDouble(),
        utama: j['utama'] as bool? ?? false,
      );

  final int id;
  final String alamat;
  final String detail;
  final double lat;
  final double lng;
  final bool utama;

  Alamat denganDetail(String detail) => Alamat(id: id, alamat: alamat, detail: detail, lat: lat, lng: lng, utama: utama);

  Map<String, dynamic> toJson() =>
      {'id': id, 'alamat': alamat, 'detail': detail, 'lat': lat, 'lng': lng, 'utama': utama};

  String get lengkap => detail.isEmpty ? alamat : '$alamat ($detail)';

  /// Bagian kota dan provinsi, contoh "Kota Medan, Sumatera Utara".
  String get kota {
    final bagian = [
      for (final b in alamat.split(','))
        if (b.trim() case final t when t.isNotEmpty && t != 'Indonesia' && t != 'Sumatra' && !RegExp(r'^[\d\s.-]+$').hasMatch(t)) t,
    ];
    return bagian.length <= 2 ? bagian.join(', ') : bagian.sublist(bagian.length - 2).join(', ');
  }
}

/// Akun yang sedang masuk.
class Pengguna {
  const Pengguna({required this.role, required this.nama, required this.noHp, this.namaUsaha, this.kategoriUsaha, this.alamat});

  factory Pengguna.fromJson(Map<String, dynamic> j) => Pengguna(
        role: UserRole.values.byName(j['peran'] as String),
        nama: j['nama'] as String,
        noHp: j['noHp'] as String,
        namaUsaha: j['namaUsaha'] as String?,
        kategoriUsaha: j['kategoriUsaha'] as String?,
        alamat: j['alamat'] == null ? null : Alamat.fromJson(j['alamat'] as Map<String, dynamic>),
      );

  final UserRole role;
  final String nama;

  /// Diawali kode negara tanpa tanda tambah, contoh "62812...".
  final String noHp;
  final String? namaUsaha;
  final String? kategoriUsaha;
  final Alamat? alamat;

  Pengguna denganAlamat(Alamat alamat) => Pengguna(
      role: role, nama: nama, noHp: noHp, namaUsaha: namaUsaha, kategoriUsaha: kategoriUsaha, alamat: alamat);

  Map<String, dynamic> toJson() => {
        'peran': role.name,
        'nama': nama,
        'noHp': noHp,
        'namaUsaha': namaUsaha,
        'kategoriUsaha': kategoriUsaha,
        'alamat': alamat?.toJson(),
      };
}
