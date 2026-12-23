import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

/// Kegagalan yang [pesan]-nya sudah siap ditampilkan ke pengguna.
class ApiError implements Exception {
  const ApiError(this.pesan, {this.status});

  final String pesan;

  /// Kode HTTP, null bila server tidak terjangkau.
  final int? status;

  @override
  String toString() => pesan;
}

/// Lapisan HTTP: alamat server, token, batas waktu, dan pesan kesalahan.
class ApiClient {
  ApiClient(this.baseUrl, {http.Client? client}) : _http = client ?? http.Client();

  final String baseUrl;
  final http.Client _http;

  String? token;

  /// Dipanggil saat server menolak token yang sedang dipakai.
  void Function()? onSesiHabis;

  static const _batas = Duration(seconds: 20);

  /// Pemeriksaan foto oleh AI dan unggahan butuh waktu lebih lama.
  static const batasLama = Duration(seconds: 90);

  Future<dynamic> get(String path, [Map<String, String>? query]) => _kirim('GET', path, query: query);
  Future<dynamic> post(String path, [Object? isi, Duration batas = _batas]) => _kirim('POST', path, isi: isi, batas: batas);
  Future<dynamic> put(String path, [Object? isi]) => _kirim('PUT', path, isi: isi);
  Future<dynamic> patch(String path, Object isi) => _kirim('PATCH', path, isi: isi);

  /// Mengunggah satu foto dan mengembalikan jawaban server.
  Future<dynamic> unggah(String path, String berkas) async {
    final req = http.MultipartRequest('POST', _url(path));
    req.files.add(await http.MultipartFile.fromPath('foto', berkas));
    return _jalankan(req, batasLama);
  }

  Uri _url(String path, [Map<String, String>? query]) => Uri.parse('$baseUrl$path').replace(queryParameters: query);

  Future<dynamic> _kirim(String metode, String path, {Map<String, String>? query, Object? isi, Duration batas = _batas}) {
    final req = http.Request(metode, _url(path, query));
    if (isi != null) {
      req.headers['content-type'] = 'application/json';
      req.body = jsonEncode(isi);
    }
    return _jalankan(req, batas);
  }

  Future<dynamic> _jalankan(http.BaseRequest req, Duration batas) async {
    final dipakai = token;
    if (dipakai != null) req.headers['authorization'] = 'Bearer $dipakai';
    final http.Response res;
    try {
      res = await _http.send(req).then(http.Response.fromStream).timeout(batas);
    } on TimeoutException {
      throw const ApiError('Server terlalu lama menjawab. Coba lagi.');
    } on Exception {
      throw const ApiError('Tidak bisa terhubung ke server. Periksa koneksi internetmu.');
    }
    final dynamic isi;
    try {
      isi = res.bodyBytes.isEmpty ? null : jsonDecode(utf8.decode(res.bodyBytes));
    } on FormatException {
      throw ApiError('Jawaban server tidak dikenali.', status: res.statusCode);
    }
    if (res.statusCode < 300) return isi;
    if (res.statusCode == 401 && dipakai != null && dipakai == token) onSesiHabis?.call();
    throw ApiError(
      isi is Map && isi['pesan'] is String ? isi['pesan'] as String : 'Terjadi gangguan. Coba lagi sebentar lagi.',
      status: res.statusCode,
    );
  }
}
