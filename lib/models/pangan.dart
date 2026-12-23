import 'kategori_pangan.dart';

/// Data pangan yang ditampilkan di kartu dan halaman detail.
///
/// Nilai bawaan mengikuti desain Figma, dipakai saat aplikasi berjalan tanpa server.
class Pangan {
  const Pangan({
    this.id = 0,
    required this.nama,
    required this.kategori,
    required this.berat,
    this.harga = '',
    this.foto = 'roti_enak',
    this.penyalur = '',
    this.jarak = '',
    this.status,
    this.penerima,
    this.pesananId,
    this.donasi = false,
    this.masaTahan = '2 Hari',
    this.terbit = '13 Agustus 2026',
    this.layak = true,
    this.rekomendasiHarga = 15000,
    this.catatan = '',
    this.diperiksaAi = true,
  });

  factory Pangan.fromJson(Map<String, dynamic> j, {required String Function(String) urlFoto}) {
    final donasi = j['tujuan'] == 'donasi';
    final harga = j['harga'] as int?;
    return Pangan(
      id: j['id'] as int,
      nama: j['nama'] as String,
      kategori: KategoriPangan.dariKode(j['kategori'] as String).label,
      berat: teksBerat(j['beratGram'] as int),
      harga: harga == null ? '' : rupiah(harga),
      foto: urlFoto(j['foto'] as String),
      penyalur: j['penjual'] as String? ?? '',
      jarak: teksJarak(j['jarakKm'] as num?),
      status: switch (j['status']) {
        'dipesan' => StatusPangan.proses,
        'selesai' => donasi ? StatusPangan.didonasikan : StatusPangan.terjual,
        _ => StatusPangan.aktif,
      },
      penerima: donasi ? j['penerima'] as String? : null,
      pesananId: j['pesananId'] as int?,
      donasi: donasi,
      masaTahan: '${j['masaTahanHari']} Hari',
      terbit: j['terbitPada'] == null ? '-' : tanggal(DateTime.parse(j['terbitPada'] as String)),
      layak: j['layak'] as bool,
      rekomendasiHarga: j['rekomendasiHarga'] as int,
      catatan: j['catatan'] as String? ?? '',
      diperiksaAi: j['sumberVerifikasi'] == 'claude',
    );
  }

  final int id;
  final String nama;
  final String kategori;
  final String berat;
  final String harga;

  /// Alamat foto di server, atau nama file di `assets/images/foods` tanpa ekstensi.
  final String foto;
  final String penyalur;
  final String jarak;
  final StatusPangan? status;

  /// Penerima donasi, null bila belum dikonfirmasi.
  final String? penerima;

  /// Pesanan yang sedang memakai pangan ini.
  final int? pesananId;
  final bool donasi;

  final String masaTahan;
  final String terbit;
  final bool layak;
  final int rekomendasiHarga;
  final String catatan;

  /// false: hasil verifikasi hanya perkiraan dari kategori dan berat.
  final bool diperiksaAi;

  /// "Rp 15.000" menjadi 15000.
  int get hargaAngka => int.tryParse(harga.replaceAll(RegExp(r'\D'), '')) ?? 0;

  /// "250g" menjadi "250gram".
  String get beratLengkap => RegExp(r'\dg$').hasMatch(berat) ? '${berat}ram' : berat;
}

/// 24000 menjadi "Rp 24.000".
String rupiah(int nilai) =>
    'Rp ${nilai.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+$)'), (_) => '.')}';

/// 250 menjadi "250g", 1500 menjadi "1,5kg".
String teksBerat(int gram) => gram < 1000 ? '${gram}g' : '${_ringkas(gram / 1000)}kg';

/// 0.25 menjadi "0,25" dan 24.0 menjadi "24".
String _ringkas(double nilai) =>
    nilai.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '').replaceFirst('.', ',');

/// Berat dalam kilogram tanpa satuan, untuk kartu dampak.
String teksKilogram(int gram) => _ringkas(gram / 1000);

String teksJarak(num? km) => km == null ? '' : km.toStringAsFixed(km < 100 ? 1 : 0);

const _bulan = [
  'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', //
  'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
];

/// "13 Agustus 2026" menurut jam ponsel.
String tanggal(DateTime waktu) {
  final t = waktu.toLocal();
  return '${t.day} ${_bulan[t.month - 1]} ${t.year}';
}

enum StatusPangan { aktif, proses, terjual, didonasikan, dijual, pengantaran, siapDiambil, selesai }
