import '../utils/app_assets.dart';

class Notifikasi {
  const Notifikasi({required this.image, required this.judul, this.sorotan, required this.isi, required this.kelompok});

  factory Notifikasi.fromJson(Map<String, dynamic> j) {
    final sorotan = j['sorotan'] as String;
    return Notifikasi(
      image: switch (j['jenis']) {
        'terjual' => AppAssets.notifTerjual,
        'donasi' => AppAssets.notifDonasi,
        'diterima' => AppAssets.notifDiterima,
        'siap' => AppAssets.notifSiap,
        'bantuan' => AppAssets.notifBantuan,
        'diantar' => AppAssets.notifDiantar,
        _ => AppAssets.popupDibatalkan,
      },
      judul: j['judul'] as String,
      sorotan: sorotan.isEmpty ? null : sorotan,
      isi: j['isi'] as String,
      kelompok: _kelompok(DateTime.parse(j['dibuatPada'] as String)),
    );
  }

  final String image;
  final String judul;

  /// Bagian awal isi yang diberi warna teal.
  final String? sorotan;
  final String isi;

  /// "Hari ini", "Kemarin", atau "Sebelumnya".
  final String kelompok;

  static String _kelompok(DateTime waktu) {
    final t = waktu.toLocal(), kini = DateTime.now();
    // Dihitung dalam UTC supaya selisih harinya selalu bulat.
    final hari = DateTime.utc(kini.year, kini.month, kini.day).difference(DateTime.utc(t.year, t.month, t.day)).inDays;
    return hari <= 0 ? 'Hari ini' : (hari == 1 ? 'Kemarin' : 'Sebelumnya');
  }
}
