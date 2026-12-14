
# NewsHub – Aplikasi Berita

NewsHub adalah aplikasi berita berbasis mobile yang dikembangkan menggunakan Flutter, PHP Native REST API, dan MySQL.

## Fitur Utama

### Guest
- Melihat daftar berita.
- Melihat detail berita.
- Mencari dan memfilter berita berdasarkan kategori.

### Member
- Registrasi dan login.
- Memberikan Like atau Dislike.
- Menambahkan dan menghapus komentar sendiri.
- Menyimpan dan menghapus bookmark.

### Admin
- Login sebagai admin.
- Mengelola berita dan kategori (CRUD).
- Melihat statistik.
- Memoderasi komentar.
- Mengelola akun member.

## Teknologi

- Flutter (Dart)
- PHP Native
- MySQL Community Server 8.x
- PDO
- REST API
- JSON

## Struktur Repository

```text
tugass_berita_mobile/
├── backend/
│   └── newshub_api/
├── docs/
│   └── screenshots/
└── README.md
```

## Konfigurasi Backend

1. Install PHP dan MySQL Community Server.
2. Buat database `newshub_rbac`.
3. Siapkan tabel database sesuai Modul 1.
4. Salin `config.example.php` menjadi `config.php`.
5. Sesuaikan konfigurasi database lokal.
6. Jalankan Apache melalui XAMPP.
7. Akses endpoint health API:

`http://localhost/newshub/api/index.php?action=health`

## Status Pengembangan

Proyek dikembangkan berdasarkan enam modul pembelajaran NewsHub.
