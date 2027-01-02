# Backend SemPat

Node.js 22 + Fastify (TypeScript) + PostgreSQL.

## Menjalankan

PostgreSQL harus menyala di port 5432. Dari folder `backend`:

```
npm install
copy .env.example .env
npm run db:siapkan
npm run db:contoh
npm run dev
```

- `db:siapkan` membuat database dan tabel. Aman diulang.
- `db:contoh` mengisi akun dan pangan contoh. Nomor dan kata sandinya ada di `src/skrip/contoh.ts`.
- Server siap bila `http://localhost:4000/sehat` menjawab `{"ok":true}`.

## Perintah lain

| Perintah | Guna |
|---|---|
| `npm test` | Tes API, memakai database terpisah `sempat_test` |
| `npm run cek` | Pemeriksaan tipe TypeScript |
| `npm run bantuan` | Memeriksa pengajuan bantuan |
| `npm run build` lalu `npm start` | Menjalankan hasil build |

## Susunan

| Folder | Isi |
|---|---|
| `migrasi/` | Tabel database (SQL) |
| `src/fitur/` | Alamat API per fitur |
| `src/layanan/` | Foto, verifikasi pangan, peta dan rute jalan, OTP |
| `src/pustaka/` | Fungsi kecil bersama |
| `src/skrip/` | Perintah `db:*` dan `bantuan` |

## Cek pangan dengan AI

Bawaannya `VERIFIKASI=aturan`: perkiraan dari kategori dan berat, foto tidak diperiksa.
Untuk memeriksa foto dengan Gemini:

1. Buat kunci di https://aistudio.google.com/api-keys
2. Di `.env`, isi `GEMINI_API_KEY` dan ubah menjadi `VERIFIKASI=gemini`
3. Jalankan ulang server

Kuota gratis cukup untuk uji coba, tapi foto yang dikirim boleh dipakai Google untuk memperbaiki produknya
dan bisa dilihat peninjau manusia. Untuk pengguna sungguhan, pakai kunci dengan penagihan aktif.
