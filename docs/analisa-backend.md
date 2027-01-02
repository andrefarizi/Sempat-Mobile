# Analisa Backend SemPat

Isi dokumen: apa yang kurang sebelum ada backend, alur yang dibangun, dan apa yang masih perlu dikerjakan sebelum rilis.

## Teknologi

| Bagian | Pilihan |
|---|---|
| Server | Node.js 22 + Fastify (TypeScript) |
| Database | PostgreSQL, port 5432, database `sempat` |
| Sesi | Token acak per perangkat, disimpan sebagai hash |
| Foto | Folder `backend/unggahan` |
| Peta | OpenStreetMap (ubin peta), Nominatim (pencarian alamat) dan OSRM (rute jalan). Dua terakhir lewat server |

## Yang kurang sebelumnya

| Kekurangan | Sekarang |
|---|---|
| Semua data contoh, hilang saat aplikasi ditutup | Tersimpan di PostgreSQL |
| Tombol lanjut tanpa memeriksa isian | Isian diperiksa di aplikasi dan di server |
| Siapa saja bisa membuka layar penjual atau pembeli | Peran diperiksa server di setiap permintaan |
| Foto, alamat, dan peta hanya gambar | Kamera/galeri, alamat, dan peta sungguhan |
| Tidak ada tampilan kosong, gagal, atau pangan tidak layak | Ditambahkan |
| Lupa kata sandi tidak menanyakan nomor | Ditambah layar isi nomor |
| Dua pembeli bisa mengambil pangan yang sama | Dikunci di database, hanya satu yang berhasil |

## Alur

**Akun.** Daftar (peran, data diri, alamat) lalu langsung masuk. Masuk: nomor + kata sandi, lalu OTP 5 angka. Lupa sandi: nomor, OTP, sandi baru, dan semua sesi lama dikeluarkan.

**Jual.** Foto + data pangan → verifikasi → penjual boleh mengubah harga → terbit (*Aktif*) → dibeli (*Proses*) → penjual kirim → pembeli konfirmasi terima (*Selesai*).

**Donasi.** Pembeli mengajukan bantuan + bukti → penjual membuat donasi → memilih penerima (terdekat atau paling membutuhkan) → kirim → penerima konfirmasi.

**Pembatalan.** Penjual bisa membatalkan pangan. Bila donasi batal, pengajuan penerima kembali ke antrean.

**Selama pesanan aktif.** Penjual dan pembeli bisa berkirim pesan, menelepon lewat aplikasi telepon, dan melihat peta.

## Belum selesai, perlu akun atau keputusan kamu

| Bagian | Keadaan sekarang | Yang diperlukan |
|---|---|---|
| OTP | Kode tampil di layar dan terminal, khusus uji | Akun penyedia SMS/WhatsApp. Server menolak jalan di mode produksi tanpa ini |
| Cek pangan AI | Perkiraan dari kategori dan berat, **foto tidak diperiksa** | Kunci API Gemini, lalu `VERIFIKASI=gemini`. Kodenya ada, belum diuji langsung |
| QRIS dan transfer | Hanya dicatat, dibayar langsung ke penjual | Akun payment gateway |
| Gosend dan Grab Express | Ongkir tetap Rp 9.000, tidak ada driver sungguhan | Kerja sama/API kurir |
| Bukti bantuan | Disetujui otomatis di laptop (`BANTUAN_OTOMATIS=true`) | Petugas pemeriksa, lewat `npm run bantuan` atau halaman admin |
| Hosting | Hanya di laptop | Server dengan https |

## Belum ada di aplikasi

- Notifikasi push. Notifikasi baru terlihat saat layarnya dibuka.
- Kirim foto di obrolan. Pesan teks diperbarui tiap 3 detik.
- Ganti nomor handphone dan tombol batal di sisi pembeli.
- Rute jalan memakai server demo OSRM, yang hanya cocok untuk uji coba. Titik toko dan penerima dikirim ke sana tanpa nama. Sebelum rilis, isi `OSRM_URL` dengan server sendiri. Bila gangguan, peta memakai garis lurus.
- Halaman syarat dan ketentuan.
- Bukti kepemilikan nomor saat daftar. Nomor baru terbukti saat masuk pertama lewat OTP.
- Chatbot Tanya Yuk masih memakai jawaban contoh.
