# Cara Mengganti URL API

## 🚀 Quick Start

Aplikasi ini sudah tidak menggunakan hardcode URL lagi! Sekarang semua URL API dikelola melalui environment variables.

### URL Saat Ini
- **Development & Production**: `http://10.4.52.201:8000/api`
- **Local Testing**: `http://localhost:8000/api`

## 📁 File Environment

### `.env` (Default)
```env
API_BASE_URL=http://10.4.52.201:8000/api
```

### `.env.development`
```env
API_BASE_URL=http://10.4.52.201:8000/api
ENABLE_LOGGING=true
ENABLE_DEBUG_MODE=true
```

### `.env.production`
```env
API_BASE_URL=http://10.4.52.201:8000/api
ENABLE_LOGGING=false
ENABLE_DEBUG_MODE=false
```

### `.env.local`
```env
API_BASE_URL=http://localhost:8000/api
```

## ⚙️ Cara Menggunakan

### 1. Menggunakan Script Otomatis
Jalankan file `run_app.bat` dan pilih environment:
```bash
run_app.bat
```

### 2. Manual dengan Flutter Command
```bash
# Development
flutter run --dart-define=ENV=development

# Production
flutter run --dart-define=ENV=production

# Local
flutter run --dart-define=ENV=local

# Default
flutter run
```

### 3. Ganti URL Secara Permanen
Edit file `.env` yang sesuai:
```env
# Ganti URL di file .env
API_BASE_URL=http://IP_BARU:PORT/api
```

## 🔧 Troubleshooting

### Jika URL Tidak Berubah
1. Pastikan file `.env` sudah diupdate
2. Restart aplikasi sepenuhnya (stop & run lagi)
3. Clear cache: `flutter clean && flutter pub get`

### Jika Error Connection
1. Pastikan server di `http://10.4.52.201:8000` sudah running
2. Cek network connectivity
3. Pastikan firewall tidak block port 8000

### Untuk Debug
Set environment ke development untuk melihat log detail:
```bash
flutter run --dart-define=ENV=development
```

## 📝 Catatan Migration

### Yang Sudah Berubah:
- ✅ `TokenService` - tidak lagi hardcode URL Railway
- ✅ `AuthService` - menggunakan endpoint constants
- ✅ `HttpClient` - menggunakan configuration system
- ✅ Environment-based configuration

### Keuntungan:
- 🔄 Easy switching antara server
- 🛡️ No more hardcoded URLs
- 🐛 Better debugging dengan logging
- 🚀 Production-ready configuration