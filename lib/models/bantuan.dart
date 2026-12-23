import 'kategori_pangan.dart';
import 'pangan.dart';

/// Tahap pengajuan bantuan pangan di layar pembeli.
enum StatusBantuan { belumAda, diajukan, ditemukan }

/// Pengajuan bantuan terakhir milik pembeli.
class PengajuanBantuan {
  const PengajuanBantuan({required this.status, this.keterangan});

  factory PengajuanBantuan.fromJson(Map<String, dynamic> j) {
    final lagi = j['bolehLagiPada'] == null ? null : DateTime.parse(j['bolehLagiPada'] as String);
    return PengajuanBantuan(
      status: switch (j['status']) {
        'ditinjau' || 'disetujui' => StatusBantuan.diajukan,
        'disalurkan' => StatusBantuan.ditemukan,
        _ => StatusBantuan.belumAda,
      },
      keterangan: switch (j['status']) {
        'ditinjau' => 'Pengajuanmu sedang ditinjau',
        'disetujui' => 'Menunggu penjual yang sesuai',
        'ditolak' => 'Pengajuan terakhir belum disetujui',
        'selesai' when lagi != null && lagi.isAfter(DateTime.now()) => 'Bisa diajukan lagi pada ${tanggal(lagi)}',
        _ => null,
      },
    );
  }

  final StatusBantuan status;

  /// Penjelasan tambahan di bawah status.
  final String? keterangan;
}

/// Calon penerima donasi.
class Penerima {
  const Penerima({this.id = 0, required this.jenis, required this.nama, required this.kebutuhan, required this.jarak, required this.cocok});

  factory Penerima.fromJson(Map<String, dynamic> j) {
    final kebutuhan = (j['kebutuhan'] as List).cast<String>();
    return Penerima(
      id: j['id'] as int,
      jenis: j['jenis'] as String,
      nama: j['nama'] as String,
      kebutuhan: kebutuhan.isEmpty ? 'Semua Pangan' : KategoriPangan.dariKode(kebutuhan.first).label,
      jarak: teksJarak(j['jarakKm'] as num),
      cocok: j['cocok'] as int,
    );
  }

  final int id;
  final String jenis;
  final String nama;
  final String kebutuhan;
  final String jarak;
  final int cocok;
}
