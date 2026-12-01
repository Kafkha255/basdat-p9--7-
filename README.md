# Sistem Informasi dan Pengelolaan Charging Station Kendaraan Listrik di IPB University

Repository proyek mata kuliah **Basis Data** oleh Kelompok 7, Paralel Praktikum 9, Program Studi Kecerdasan Buatan, IPB University.

## Deskripsi Proyek

Proyek ini bertujuan merancang dan mengimplementasikan sistem informasi untuk mengelola fasilitas charging station kendaraan listrik di lingkungan IPB University.

Sistem dirancang untuk mendukung pengelolaan data charging station, charging point, tipe charger, pengguna, kendaraan, reservasi, sesi charging, jadwal operasional, serta maintenance.

Melalui sistem ini, pengelolaan informasi fasilitas dan aktivitas penggunaan charging station diharapkan dapat dilakukan secara lebih terstruktur.

## Tujuan Proyek

- Mengelola data charging station beserta lokasi dan statusnya.
- Mengelola data charging point dan tipe charger.
- Menyimpan data pengguna, mahasiswa, dosen, dan kendaraan.
- Mencatat reservasi charging point berdasarkan tanggal dan waktu.
- Mencatat aktivitas sesi charging.
- Mengelola jadwal operasional dan kegiatan maintenance.
- Mendukung pencarian informasi dan pengelolaan fasilitas charging station.

## Fitur Implementasi

Implementasi aplikasi web mencakup pengelolaan data reservasi dengan operasi CRUD (*Create, Read, Update, Delete*).

- **Create:** Menambahkan data reservasi.
- **Read:** Menampilkan daftar reservasi.
- **Update:** Mengubah informasi reservasi.
- **Delete:** Menghapus data reservasi.

Aplikasi juga dilengkapi validasi untuk membantu menjaga konsistensi data, termasuk validasi formulir, waktu reservasi, dan benturan jadwal.

## Teknologi yang Digunakan

- **PostgreSQL** — Sistem manajemen basis data.
- **PHP** — Pengembangan aplikasi web.
- **HTML dan CSS** — Struktur dan tampilan antarmuka web.
- **DBeaver** — Pengelolaan dan administrasi basis data.
- **Git dan GitHub** — Version control dan penyimpanan repository proyek.

## Struktur Repository

```text
basdat-p9-7/
├── database/
│   └── charging_station_db.sql
│
├── dokumentasi singkat/
│   └── Dokumentasi Singkat Kel 7 Basis Data P9_Sistem Informasi dan Pengelolaan Charging Station Kendaraan Listrik di IPB University.pdf
│
├── screenshots/
│   ├── 01_read_daftar_reservasi.png
│   ├── 02_create_form_reservasi.png
│   ├── 03_read_setelah_tambah_reservasi.png
│   └── ....
│
├── source code web/
│   ├── db.example.php
│   ├── index.php
│   ├── tambah.php
│   ├── edit.php
│   ├── hapus.php
│   ├── style.css
│   └── logo-ipb.png
│
└── .gitignore
```

**Catatan:** File `db.php` yang berisi konfigurasi koneksi lokal tidak disertakan dalam repository demi keamanan kredensial.

## Anggota Kelompok

| No. | Nama | NIM |
|---|---|---|
| 1 | Naima Sahitya Andini | M0405251039 |
| 2 | Kafkha Aika Putera Mahardhika | M0405251015 |
| 3 | Arka Vanno Jibrilian | M0405251072 |

## Identitas Mata Kuliah

- Mata Kuliah: Basis Data
- Bidang/Departemen: Ilmu Komputer
- Kelompok: 7
- Paralel Praktikum: 9
- Program Studi Seluruh Anggota: Kecerdasan Buatan
- Institusi: IPB University
- Tahun: 2026

---

**IPB University — 2026**
