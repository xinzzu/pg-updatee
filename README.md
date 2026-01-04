# 🏥 PGCard - Healthcare Management App

Aplikasi manajemen kesehatan berbasis Flutter untuk mengelola data pasien, dokter, dan rekam medis dengan fitur QR code scanning.

## ✨ Fitur Utama

- 🔐 **Autentikasi** - Login dengan token-based authentication
- 👤 **Manajemen Pasien** - Kelola data dan kartu pasien
- 👨‍⚕️ **Manajemen Dokter** - Informasi detail dokter
- 📋 **Rekam Medis** - Pengelolaan medical records
- 📅 **Janji Temu** - Sistem appointment/perjanjian
- 📱 **QR Code Scanner** - Scan QR untuk akses cepat data pasien

## 🛠️ Tech Stack

- **Framework**: Flutter 3.6+
- **State Management**: Provider
- **API Client**: Retrofit, Dio
- **Storage**: SharedPreferences, Flutter Secure Storage
- **QR Code**: qr_flutter, mobile_scanner
- **Other**: flutter_dotenv, image_picker, url_launcher

## 📁 Struktur Project

```
lib/
├── config/        # Konfigurasi aplikasi
├── models/        # Data models
├── pages/         # UI screens
│   ├── login/     # Halaman login
│   ├── main/      # Halaman utama & navigasi
│   └── ...
├── providers/     # State management (Provider)
├── services/      # API & business logic
├── utils/         # Helper & utilities
└── widgets/       # Reusable widgets
```

## 🚀 Getting Started

### Prerequisites

- Flutter SDK ^3.6.0
- Dart SDK
- Android Studio / VS Code

### Installation

1. Clone repository
   ```bash
   git clone <repository-url>
   cd pg-updatee-Final
   ```

2. Install dependencies
   ```bash
   flutter pub get
   ```

3. Setup environment variables
   ```bash
   # Copy dan sesuaikan file .env
   cp .env.development .env
   ```

4. Run the app
   ```bash
   flutter run
   ```

   Atau gunakan script yang tersedia:
   ```bash
   ./run_app.bat
   ```

## ⚙️ Konfigurasi

Lihat dokumentasi lengkap untuk konfigurasi:
- 📄 [API Configuration Guide](API_CONFIGURATION_GUIDE.md)
- 📄 [Access Token Implementation](ACCESS_TOKEN_IMPLEMENTATION.md)
- 📄 [Cara Ganti URL](CARA_GANTI_URL.md)

## 📱 Screenshots

*Coming soon*

## 📝 License

This project is private and not licensed for public distribution.
