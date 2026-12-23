/// Kategori pangan; urutannya sama dengan daftar kategori di layar.
enum KategoriPangan {
  pokok('pokok', 'Kebutuhan Pokok'),
  sayurBuah('sayur_buah', 'Sayur & Buah'),
  siapSaji('siap_saji', 'Makanan Siap Saji'),
  rotiKue('roti_kue', 'Roti & Kue'),
  lainnya('lainnya', 'Lainnya');

  const KategoriPangan(this.kode, this.label);

  /// Kode yang dipakai server.
  final String kode;
  final String label;

  static KategoriPangan dariKode(String kode) => values.firstWhere((k) => k.kode == kode, orElse: () => lainnya);
}
