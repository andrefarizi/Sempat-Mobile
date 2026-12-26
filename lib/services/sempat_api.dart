import 'package:latlong2/latlong.dart' show LatLng;

import '../models/bantuan.dart';
import '../models/kategori_pangan.dart';
import '../models/notifikasi.dart';
import '../models/pangan.dart';
import '../models/pengguna.dart';
import '../models/pesanan.dart';
import 'api_client.dart';

typedef Json = Map<String, dynamic>;

/// Kode OTP yang sedang ditunggu.
class PermintaanOtp {
  const PermintaanOtp({required this.id, required this.noHp, this.kodeUji});

  final String id;
  final String noHp;

  /// Hanya dikirim server saat development, supaya bisa diuji tanpa SMS.
  final String? kodeUji;
}

/// Hasil masuk atau mendaftar.
typedef Sesi = ({String token, Pengguna pengguna});

/// Seluruh permintaan ke backend SEMPAT.
class SempatApi {
  const SempatApi(this.client);

  final ApiClient client;

  String _foto(String path) => '${client.baseUrl}$path';
  Pangan _pangan(dynamic j) => Pangan.fromJson(j as Json, urlFoto: _foto);
  Pesanan _pesanan(dynamic j) => Pesanan.fromJson(j as Json, urlFoto: _foto);
  Sesi _sesi(dynamic j) =>
      (token: (j as Json)['token'] as String, pengguna: Pengguna.fromJson(j['pengguna'] as Json));

  // Akun
  Future<Sesi> daftar(Json data) async => _sesi(await client.post('/auth/daftar', data));

  Future<PermintaanOtp> masuk(String noHp, String kataSandi) =>
      _otp('/auth/masuk', {'noHp': noHp, 'kataSandi': kataSandi}, noHp);

  Future<PermintaanOtp> lupaSandi(String noHp) => _otp('/auth/lupa-sandi', {'noHp': noHp}, noHp);

  Future<PermintaanOtp> kirimUlangOtp(PermintaanOtp otp) => _otp('/auth/otp/kirim-ulang', {'otpId': otp.id}, otp.noHp);

  Future<PermintaanOtp> _otp(String path, Json isi, String noHp) async {
    final j = await client.post(path, isi) as Json;
    return PermintaanOtp(id: j['otpId'] as String, noHp: noHp, kodeUji: j['kodeUji'] as String?);
  }

  Future<Sesi> verifikasiMasuk(PermintaanOtp otp, String kode) async =>
      _sesi(await client.post('/auth/otp/verifikasi', {'otpId': otp.id, 'kode': kode}));

  /// Mengembalikan izin sekali pakai untuk [sandiBaru].
  Future<String> verifikasiLupaSandi(PermintaanOtp otp, String kode) async =>
      (await client.post('/auth/otp/verifikasi', {'otpId': otp.id, 'kode': kode}) as Json)['izin'] as String;

  Future<void> sandiBaru(String izin, String kataSandi) =>
      client.post('/auth/sandi-baru', {'izin': izin, 'kataSandi': kataSandi});

  Future<void> keluar() => client.post('/auth/keluar');

  Future<Pengguna> saya() async => Pengguna.fromJson(await client.get('/saya') as Json);
  Future<Pengguna> ubahNama(String nama) async => Pengguna.fromJson(await client.patch('/saya', {'nama': nama}) as Json);
  Future<void> ubahSandi(String lama, String baru) => client.put('/saya/kata-sandi', {'lama': lama, 'baru': baru});

  // Alamat
  Future<List<Alamat>> daftarAlamat() async => _daftar(await client.get('/alamat'), Alamat.fromJson);
  Future<Alamat> tambahAlamat(Alamat a) async => Alamat.fromJson(await client.post('/alamat', a.toJson()..remove('id')) as Json);
  Future<Alamat> pilihAlamat(int id) async => Alamat.fromJson(await client.put('/alamat/$id/utama') as Json);
  Future<List<Alamat>> cariAlamat(String kata) async => _daftar(await client.get('/peta/cari', {'q': kata}), Alamat.fromJson);
  Future<Alamat> alamatDiTitik(double lat, double lng) async =>
      Alamat.fromJson(await client.get('/peta/titik', {'lat': '$lat', 'lng': '$lng'}) as Json);

  // Pangan: penjual
  Future<Pangan> verifikasiPangan({
    required bool donasi,
    required String nama,
    required KategoriPangan kategori,
    required int beratGram,
    required String berkasFoto,
  }) async {
    final foto = (await client.unggah('/unggahan/pangan', berkasFoto) as Json)['foto'];
    return _pangan(await client.post(
      '/pangan',
      {'tujuan': donasi ? 'donasi' : 'jual', 'nama': nama, 'kategori': kategori.kode, 'beratGram': beratGram, 'foto': foto},
      ApiClient.batasLama,
    ));
  }

  Future<void> terbitkanPangan(int id, {int? harga}) => client.post('/pangan/$id/terbitkan', {'harga': ?harga});
  Future<void> batalkanPangan(int id) => client.post('/pangan/$id/batalkan');
  Future<List<Pangan>> panganSaya() async => _daftar(await client.get('/penjual/pangan'), _pangan);

  /// Berat terjual dan terdonasikan hari ini dalam gram.
  Future<({int terjual, int didonasikan})> dampakHariIni() async {
    final j = await client.get('/penjual/dampak') as Json;
    return (terjual: j['terjualGram'] as int, didonasikan: j['didonasikanGram'] as int);
  }

  Future<List<Penerima>> calonPenerima(int panganId, {required bool terdekat}) async => _daftar(
      await client.get('/pangan/$panganId/penerima', {'urut': terdekat ? 'terdekat' : 'membutuhkan'}), Penerima.fromJson);

  Future<void> salurkan(int panganId, int pengajuanId) => client.post('/pangan/$panganId/salurkan', {'pengajuanId': pengajuanId});

  // Pangan: pembeli
  Future<List<Pangan>> cariPangan({String cari = '', KategoriPangan? kategori, bool terbaru = false, int jumlah = 50}) async => _daftar(
      await client.get('/pangan', {
        if (cari.isNotEmpty) 'cari': cari,
        'kategori': ?kategori?.kode,
        'urut': terbaru ? 'terbaru' : 'terdekat',
        'jumlah': '$jumlah',
      }),
      _pangan);

  // Pesanan
  Future<Pesanan> pesan(Pangan pangan, {String? kurir, required MetodeBayar metodeBayar, required int total}) async =>
      _pesanan(await client.post('/pesanan', {
        'panganId': pangan.id,
        'pengiriman': kurir == null ? 'ambil' : 'antar',
        'kurir': ?kurir,
        'metodeBayar': metodeBayar.name,
        'total': total,
      }));

  Future<List<Pesanan>> pesananSaya({required bool bantuan}) async =>
      _daftar(await client.get('/pesanan', {'jenis': bantuan ? 'bantuan' : 'pembelian'}), _pesanan);

  Future<Pesanan> pesanan(int id) async => _pesanan(await client.get('/pesanan/$id'));
  /// Rute lewat jalan antara toko dan penerima.
  Future<List<LatLng>> rutePesanan(int id) async {
    final isi = await client.get('/pesanan/$id/rute') as Json;
    return [
      for (final t in isi['titik'] as List)
        LatLng(((t as List)[0] as num).toDouble(), (t[1] as num).toDouble()),
    ];
  }

  Future<Pesanan> kirimPesanan(int id) async => _pesanan(await client.post('/pesanan/$id/kirim'));
  Future<Pesanan> selesaikanPesanan(int id) async => _pesanan(await client.post('/pesanan/$id/selesai'));
  Future<void> batalkanPesanan(int id) => client.post('/pesanan/$id/batalkan');

  Future<({bool berakhir, List<Pesan> pesan})> obrolan(int pesananId, {int setelah = 0}) async {
    final j = await client.get('/pesanan/$pesananId/pesan', {'setelah': '$setelah'}) as Json;
    return (berakhir: j['berakhir'] as bool, pesan: _daftar(j['pesan'], Pesan.fromJson));
  }

  Future<void> kirimPesan(int pesananId, String isi) => client.post('/pesanan/$pesananId/pesan', {'isi': isi});

  // Bantuan dan notifikasi
  Future<PengajuanBantuan> bantuan() async => PengajuanBantuan.fromJson(await client.get('/bantuan') as Json);

  Future<void> ajukanBantuan(
      {required String nama, required String mewakili, required String alasan, required String berkasBukti}) async {
    final bukti = (await client.unggah('/unggahan/bukti', berkasBukti) as Json)['foto'];
    await client.post('/bantuan', {'nama': nama, 'mewakili': mewakili, 'alasan': alasan, 'bukti': bukti});
  }

  Future<List<Notifikasi>> notifikasi() async => _daftar(await client.get('/notifikasi'), Notifikasi.fromJson);

  static List<T> _daftar<T>(dynamic isi, T Function(Json) buat) => [for (final j in isi as List) buat(j as Json)];
}

/// Menunggu dua permintaan sekaligus. Bila salah satu gagal, [ApiError]-nya diteruskan apa adanya.
Future<(A, B)> sekaligus<A, B>(Future<A> a, Future<B> b) async {
  await Future.wait<void>([a, b]);
  return (await a, await b);
}
