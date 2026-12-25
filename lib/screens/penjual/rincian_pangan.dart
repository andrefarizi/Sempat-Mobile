import '../../models/pangan.dart';
import '../../models/pesanan.dart';
import '../../services/api_client.dart';
import '../../services/sempat_api.dart';

/// Pangan milik penjual beserta pesanannya, null bila belum ada pembeli atau penerima.
typedef RincianPangan = ({Pangan pangan, Pesanan? pesanan});

/// Memuat keadaan terbaru [awal], termasuk pesanan yang baru masuk.
Future<RincianPangan> muatRincian(SempatApi api, Pangan awal) async {
  final pangan = awal.pesananId != null ? awal : (await api.panganSaya()).where((p) => p.id == awal.id).firstOrNull;
  if (pangan == null) throw const ApiError('Pangan ini sudah tidak aktif. Masa tahannya habis atau sudah dibatalkan.');
  return (pangan: pangan, pesanan: pangan.pesananId == null ? null : await api.pesanan(pangan.pesananId!));
}
