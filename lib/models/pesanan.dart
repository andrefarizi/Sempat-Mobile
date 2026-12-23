import 'pangan.dart';

enum StatusPesanan { disiapkan, dikirim, selesai, dibatalkan }

enum MetodeBayar {
  tunai('Tunai'),
  qris('QRIS'),
  transfer('Transfer Bank');

  const MetodeBayar(this.label);

  final String label;
}

/// Penjual atau pembeli pada sebuah pesanan. Nilai null berarti disembunyikan server.
class Pihak {
  const Pihak({this.nama, this.alamat, this.lat, this.lng, this.noHp});

  factory Pihak.fromJson(Map<String, dynamic> j) => Pihak(
        nama: j['nama'] as String?,
        alamat: j['alamat'] as String?,
        lat: (j['lat'] as num?)?.toDouble(),
        lng: (j['lng'] as num?)?.toDouble(),
        noHp: j['noHp'] as String?,
      );

  final String? nama;
  final String? alamat;
  final double? lat;
  final double? lng;
  final String? noHp;
}

/// Pesanan pembelian atau penyaluran bantuan.
class Pesanan {
  const Pesanan({
    required this.id,
    required this.bantuan,
    required this.status,
    required this.pangan,
    required this.antar,
    this.kurir,
    required this.total,
    this.metodeBayar,
    required this.penjual,
    required this.pembeli,
    required this.dibuat,
    this.estimasiTiba,
  });

  factory Pesanan.fromJson(Map<String, dynamic> j, {required String Function(String) urlFoto}) => Pesanan(
        id: j['id'] as int,
        bantuan: j['jenis'] == 'bantuan',
        status: StatusPesanan.values.byName(j['status'] as String),
        pangan: Pangan.fromJson(j['pangan'] as Map<String, dynamic>, urlFoto: urlFoto),
        antar: j['pengiriman'] == 'antar',
        kurir: j['kurir'] as String?,
        total: j['total'] as int,
        metodeBayar: j['metodeBayar'] == null ? null : MetodeBayar.values.byName(j['metodeBayar'] as String),
        penjual: Pihak.fromJson(j['penjual'] as Map<String, dynamic>),
        pembeli: Pihak.fromJson(j['pembeli'] as Map<String, dynamic>),
        dibuat: DateTime.parse(j['dibuatPada'] as String),
        estimasiTiba: j['estimasiTiba'] == null ? null : DateTime.parse(j['estimasiTiba'] as String),
      );

  final int id;
  final bool bantuan;
  final StatusPesanan status;
  final Pangan pangan;
  final bool antar;
  final String? kurir;
  final int total;
  final MetodeBayar? metodeBayar;
  final Pihak penjual;
  final Pihak pembeli;
  final DateTime dibuat;
  final DateTime? estimasiTiba;

  bool get berjalan => status == StatusPesanan.disiapkan || status == StatusPesanan.dikirim;

  /// Nama jasa kurir pilihan pembeli. Donasi diantar oleh penyalurnya sendiri.
  String get pengantar => kurir ?? 'Diantar Penyalur';

  /// "7 Menit", atau null bila belum dikirim.
  String? get sisaWaktu {
    final tiba = estimasiTiba;
    if (tiba == null) return null;
    final menit = (tiba.difference(DateTime.now()).inSeconds / 60).ceil();
    return menit <= 0 ? 'Segera Tiba' : '$menit Menit';
  }

  /// Label di kartu daftar pesanan pembeli.
  StatusPangan get label => switch (status) {
        StatusPesanan.dikirim => antar ? StatusPangan.pengantaran : StatusPangan.siapDiambil,
        StatusPesanan.selesai || StatusPesanan.dibatalkan => StatusPangan.selesai,
        StatusPesanan.disiapkan => StatusPangan.proses,
      };
}

/// Satu pesan di ruang obrolan pesanan.
class Pesan {
  const Pesan({required this.id, required this.dariSaya, required this.isi});

  factory Pesan.fromJson(Map<String, dynamic> j) =>
      Pesan(id: j['id'] as int, dariSaya: j['dariSaya'] as bool, isi: j['isi'] as String);

  final int id;
  final bool dariSaya;
  final String isi;
}
