# Implementasi Access Token - PGCard Frontend

## Overview
Dokumentasi ini menjelaskan implementasi access token di aplikasi PGCard Flutter frontend setelah penambahan access token di migration backend.

## Struktur Implementasi

### 1. HTTP Client (`lib/services/http_client.dart`)
- **Singleton pattern** untuk konsistensi HTTP client di seluruh aplikasi
- **Automatic token injection** - Token otomatis ditambahkan ke header Authorization
- **Auto-logout on token expiry** - Ketika server mengembalikan 401/403, user otomatis logout
- **Centralized error handling** - Semua error HTTP ditangani di satu tempat

```dart
// Penggunaan otomatis di semua HTTP request
final response = await HttpClient().dio.get('/endpoint');
```

### 2. Token Service (`lib/services/token_service.dart`)
- **Token management** - Menyimpan, mengambil, dan menghapus token
- **Refresh token support** - Support untuk refresh access token
- **Backward compatibility** - Migrasi dari format token lama
- **Multiple token types** - Support access_token dan refresh_token

### 3. Auth Service (`lib/services/auth_service.dart`)
- **Login functionality** - Handle login dan penyimpanan token
- **Token validation** - Validasi token dengan server
- **Logout functionality** - Clear semua token dan data auth

### 4. Auth Guard (`lib/utils/auth_guard.dart`)
- **Global logout handler** - Force logout dari mana saja dalam app
- **Navigation management** - Handle redirect ke login page
- **User feedback** - Tampilkan pesan saat token expired

### 5. Auth Wrapper (`lib/widgets/auth_wrapper.dart`)
- **App startup authentication** - Cek auth status saat app dibuka
- **Loading state** - Tampilkan loading saat cek auth
- **Auto-redirect** - Langsung ke home jika sudah login, ke login jika belum

## Flow Authentikasi

### Login Flow
1. User input credentials di `LoginScreen`
2. `LoginProvider` call `AuthService.login()`
3. `AuthService` kirim request ke `/auth/login`
4. Server return `access_token` (dan `refresh_token` jika ada)
5. `TokenService` simpan token ke `SharedPreferences`
6. User redirect ke `MainScreen`

### Request Flow
1. App membuat HTTP request melalui `HttpClient`
2. `HttpClient` otomatis inject `Authorization: Bearer <token>` ke header
3. Server process request dengan token
4. Jika token valid → return data
5. Jika token expired → return 401/403
6. `HttpClient` detect 401/403 → trigger auto-logout

### Logout Flow
1. User pilih logout atau token expired
2. `AuthGuard.forceLogout()` atau `AuthService.logout()`
3. `TokenService.clearTokens()` hapus semua token
4. User redirect ke `LoginScreen`

## Perubahan dari Implementasi Sebelumnya

### Before
```dart
// Manual token handling di setiap service
SharedPreferences prefs = await SharedPreferences.getInstance();
String? token = prefs.getString('token');

final response = await dio.get(
  'https://api.example.com/endpoint',
  options: Options(
    headers: {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    },
  ),
);
```

### After
```dart
// Otomatis token handling
final response = await HttpClient().dio.get('/endpoint');
// Token otomatis ditambahkan, base URL otomatis, error handling otomatis
```

## Fitur Keamanan

### 1. Automatic Token Expiry Handling
- Semua 401/403 response otomatis trigger logout
- User tidak bisa menggunakan expired token

### 2. Secure Token Storage
- Token disimpan di `SharedPreferences` (encrypted on device)
- Multiple token format support untuk upgrade

### 3. Global Logout Management
- Logout bisa dipanggil dari mana saja dalam app
- Konsisten clear semua auth data

### 4. Request Logging
- Semua HTTP request/response di-log untuk debugging
- Token di-hide dari log untuk keamanan

## Penggunaan

### Untuk Service Baru
```dart
import 'package:dio/dio.dart';
import '../services/http_client.dart';

class NewService {
  final Dio _dio = HttpClient().dio;
  
  Future<Data> fetchData() async {
    // Token otomatis ditambahkan
    final response = await _dio.get('/new-endpoint');
    return Data.fromJson(response.data['data']);
  }
}
```

### Untuk Force Logout
```dart
import '../utils/auth_guard.dart';

// Logout dari mana saja dengan pesan
await AuthGuard.forceLogout(
  message: 'Sesi Anda telah berakhir'
);
```

### Untuk Cek Auth Status
```dart
import '../services/auth_service.dart';

final authService = AuthService();
final isAuthenticated = await authService.validateToken();
```

## Testing

### Test Login
1. Buka app
2. Input credentials yang benar
3. Verify redirect ke home page
4. Verify token tersimpan di SharedPreferences

### Test Auto-Logout
1. Login dengan credentials yang benar
2. Wait until token expired (atau hapus token manual)
3. Lakukan request yang memerlukan auth
4. Verify auto-logout dan redirect ke login

### Test Token Persistence
1. Login dengan credentials yang benar
2. Close app
3. Open app lagi
4. Verify masih login (jika token belum expired)

## Troubleshooting

### Issue: Token tidak tersimpan
- Cek apakah backend mengirim `access_token` dalam response
- Cek log untuk error saat save token

### Issue: Auto-logout tidak berfungsi
- Cek apakah `AuthGuard.navigatorKey` sudah di-set di `MaterialApp`
- Cek log untuk error HTTP interceptor

### Issue: Request tidak include token
- Cek apakah menggunakan `HttpClient().dio` bukan `Dio()` langsung
- Cek apakah token ada di SharedPreferences

## Backend Requirements

Backend harus mengirim response login dalam format:
```json
{
  "meta": {
    "success": true,
    "message": "Login successful"
  },
  "data": {
    "access_token": "eyJ0eXAiOiJKV1QiLCJhbGciOiJIUzI1NiJ9...",
    "refresh_token": "optional_refresh_token_here"
  }
}
```

Dan endpoint yang memerlukan auth harus accept header:
```
Authorization: Bearer <access_token>
```
