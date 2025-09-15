# API Configuration Management Guide

## Overview
Sistem konfigurasi API yang bersih dan mudah dikelola untuk aplikasi PGCard. Semua URL API, timeout, dan konfigurasi lainnya dikelola melalui environment variables.

## Struktur File

```
lib/
├── config/
│   ├── app_config.dart       # Main configuration class
│   └── api_endpoints.dart    # All API endpoints constants
├── services/
│   ├── http_client.dart      # Enhanced HTTP client
│   └── example_api_service.dart # Usage examples
└── main.dart                 # App initialization

Root/
├── .env                      # Default environment
├── .env.development         # Development environment
└── .env.production          # Production environment
```

## Environment Files

### .env (Default)
```env
API_BASE_URL=https://web-production-5c9b2.up.railway.app/api
API_TIMEOUT=30000
API_MAX_RETRIES=5
ENVIRONMENT=development
ENABLE_LOGGING=true
ENABLE_DEBUG_MODE=true
```

### .env.development
```env
API_BASE_URL=http://localhost:8000/api
ENVIRONMENT=development
ENABLE_LOGGING=true
ENABLE_DEBUG_MODE=true
```

### .env.production
```env
API_BASE_URL=https://web-production-5c9b2.up.railway.app/api
ENVIRONMENT=production
ENABLE_LOGGING=false
ENABLE_DEBUG_MODE=false
```

## Cara Menggunakan

### 1. Basic Setup di main.dart
```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize configuration
  await AppConfig.initialize(); // Default .env
  // atau
  await AppConfig.initialize(environment: 'development');
  
  // Initialize HTTP client
  await HttpClient().initialize();
  
  runApp(MyApp());
}
```

### 2. Menggunakan Endpoints
```dart
import '../config/api_endpoints.dart';
import '../services/http_client.dart';

class AuthService {
  final HttpClient _httpClient = HttpClient();
  
  Future<void> login(String email, String password) async {
    final response = await _httpClient.requestWithRetry(
      () => _httpClient.dio.post(
        ApiEndpoints.login, // Bukan hardcode URL!
        data: {'email': email, 'password': password},
      ),
      endpoint: 'Login',
    );
  }
}
```

### 3. Menggunakan Configuration
```dart
import '../config/app_config.dart';

class SomeService {
  final AppConfig _config = AppConfig();
  
  void someMethod() {
    print('Base URL: ${_config.baseUrl}');
    print('Environment: ${_config.environment}');
    print('Is Development: ${_config.isDevelopment}');
    
    if (_config.enableLogging) {
      print('Logging is enabled');
    }
  }
}
```

## Keuntungan Sistem Ini

### 1. **Environment-based Configuration**
- Development: `http://localhost:8000/api`
- Production: `https://web-production-5c9b2.up.railway.app/api`
- Staging: Easy to add

### 2. **Centralized Endpoints**
```dart
// Sebelum (buruk):
_httpClient.dio.post('/auth/login');
_httpClient.dio.post('/authenticate');  // Inconsistent!

// Sesudah (baik):
_httpClient.dio.post(ApiEndpoints.login);
_httpClient.dio.post(ApiEndpoints.register);
```

### 3. **Feature Flags**
```dart
if (_config.enableRetryMechanism) {
  // Retry logic enabled
}

if (_config.enableHealthCheck) {
  // Health check before API calls
}
```

### 4. **Dynamic Configuration**
```dart
// Switch environment runtime (untuk testing)
await _config.reload(environment: 'production');
```

### 5. **Better Debugging**
```dart
// Development: Full logging
// Production: Error logging only
if (_config.enableDebugMode) {
  _logger.d('Request details: ${options.data}');
}
```

## Migrasi dari Kode Lama

### Sebelum:
```dart
class HttpClient {
  static const String baseUrl = 'https://web-production-5c9b2.up.railway.app/api';
  static const int maxRetries = 5;
  
  // Hardcoded values di mana-mana
}
```

### Sesudah:
```dart
class HttpClient {
  late final AppConfig _config;
  
  Future<void> initialize() async {
    _config = AppConfig();
    // Configuration loaded from .env
  }
  
  Dio get dio {
    _dio.options.baseUrl = _config.baseUrl; // Dynamic!
    _dio.options.connectTimeout = _config.apiTimeoutDuration;
  }
}
```

## Best Practices

### 1. **Always Use Endpoints Constants**
```dart
// ✅ Good
_httpClient.dio.get(ApiEndpoints.doctors);
_httpClient.dio.get(ApiEndpoints.doctorById('123'));

// ❌ Bad
_httpClient.dio.get('/doctor');
_httpClient.dio.get('/doctor/123');
```

### 2. **Use Configuration Properties**
```dart
// ✅ Good
if (_config.enableRetryMechanism) {
  await requestWithRetry();
}

// ❌ Bad
const enableRetry = true; // Hardcoded
```

### 3. **Proper Error Handling**
```dart
try {
  final response = await _httpClient.requestWithRetry(
    () => _httpClient.dio.get(ApiEndpoints.doctors),
    endpoint: 'Get Doctors', // For better logging
  );
} catch (e) {
  // Handle error appropriately
}
```

### 4. **Environment-Specific Behavior**
```dart
if (_config.isDevelopment) {
  // Development-only features
  print('Debug info: ${response.data}');
}

if (_config.isProduction) {
  // Production optimizations
  await analytics.track('api_call');
}
```

## Troubleshooting

### 1. **Configuration Not Loading**
```dart
// Check if .env file exists and is properly formatted
// Ensure pubspec.yaml includes .env in assets
try {
  await AppConfig.initialize();
} catch (e) {
  print('Config error: $e');
  // App will use fallback values
}
```

### 2. **Endpoint Not Found**
```dart
// Use endpoint validation
if (ApiEndpoints.isValidEndpoint('/some/endpoint')) {
  // Safe to use
}

// Debug all endpoints
print(ApiEndpoints.getAllEndpoints());
```

### 3. **Environment Switching**
```dart
// For testing different environments
await AppConfig().reload(environment: 'staging');
await HttpClient().initialize(); // Re-initialize
```

## Monitoring & Debugging

### 1. **Configuration Info**
```dart
final config = AppConfig();
print('Current config: ${config.toMap()}');
```

### 2. **Endpoint Testing**
```dart
final service = ExampleApiService();
final results = await service.testEndpointsAvailability();
print('Endpoint status: $results');
```

### 3. **Health Monitoring**
```dart
final isHealthy = await service.checkServerHealth();
if (!isHealthy) {
  // Handle server issues
}
```

## Performance Benefits

1. **Lazy Loading**: Configuration loaded once, cached afterwards
2. **Smart Retry**: Configurable retry mechanism untuk Railway cold starts
3. **Conditional Logging**: No performance impact di production
4. **Connection Pooling**: Single Dio instance dengan proper configuration

## Security Benefits

1. **No Hardcoded URLs**: Semua URL dari environment variables
2. **Environment Isolation**: Development tidak bisa hit production secara tidak sengaja
3. **Token Management**: Automatic token injection dan refresh
4. **Configurable Security**: Different security levels per environment