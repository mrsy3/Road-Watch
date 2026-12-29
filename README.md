<div align="center">
  <h1>🛣️ RoadWatch Babel</h1>
  <p><strong>Aplikasi Mobile Pelaporan Kondisi Jalan & Infrastruktur di Bangka Belitung</strong></p>
  <p>Proyek Akhir (UAS) Mata Kuliah <em>Pemrograman Aplikasi Bergerak (PAB)</em> — Semester 3</p>

  <p>
    <img src="https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter" />
    <img src="https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white" alt="Dart" />
    <img src="https://img.shields.io/badge/Firebase-FFCA28?style=for-the-badge&logo=firebase&logoColor=black" alt="Firebase" />
    <img src="https://img.shields.io/badge/Platform-Android-3DDC84?style=for-the-badge&logo=android&logoColor=white" alt="Android" />
  </p>
</div>

---

## 📌 Tentang Aplikasi

**RoadWatch Babel** adalah aplikasi mobile berbasis **Flutter** dan **Firebase** yang dirancang untuk memudahkan masyarakat di Kepulauan Bangka Belitung dalam memantau dan melaporkan kondisi jalan secara terstruktur. Aplikasi ini mengusung antarmuka bertema **Ocean Blue** (`#0F4C81` – `#0284C7`) yang bersih dan mudah digunakan di perangkat Android.

## ✨ Fitur Utama

- **Autentikasi Pengguna (Login & Register)**
  - Pendaftaran akun baru untuk masyarakat/warga dengan peran default sebagai pengguna biasa.
  - Akses khusus Admin untuk pengelolaan dan pemantauan data laporan.
- **Pelaporan Berbasis Lokasi**
  - Integrasi `geolocator` untuk membantu menentukan titik koordinat lokasi jalan yang dilaporkan.
- **Sinkronisasi Data Real-Time**
  - Terhubung dengan layanan backend Firebase (`firebase_auth` & Cloud Firestore) melalui `RoadWatchService`.
- **Desain UI/UX Ocean Blue**
  - Tampilan konsisten mulai dari ikon aplikasi, splash screen, halaman autentikasi, hingga beranda utama.

## 🛠️ Teknologi yang Digunakan

| Komponen | Teknologi |
| :--- | :--- |
| **Framework** | Flutter & Dart |
| **Backend & Database** | Firebase (Authentication & Cloud Firestore) |
| **Layanan Lokasi** | `geolocator` |
| **Target Platform** | Android |

## 📂 Struktur Proyek (Ringkas)

```text
road_watch/
├── android/                  # Konfigurasi native Android & launcher icons
├── assets/                   # Aset gambar & ikon aplikasi
├── lib/
│   ├── main.dart             # Entry point aplikasi
│   ├── screens/
│   │   └── auth/
│   │       └── auth_screen.dart   # Halaman Login & Register (Ocean Blue)
│   └── services/
│       └── roadwatch_service.dart # Layanan integrasi backend & autentikasi
└── pubspec.yaml              # Dependensi & konfigurasi proyek