import '../config/app_config.dart';
import '../config/api_endpoints.dart';
import 'http_client.dart';

/// Service untuk mendemonstrasikan penggunaan configuration dan endpoints
/// yang bersih dan mudah dipahami
class ExampleApiService {
  final HttpClient _httpClient = HttpClient();
  final AppConfig _config = AppConfig();

  /// Contoh: Login dengan menggunakan endpoint yang sudah didefinisikan
  Future<Map<String, dynamic>?> login(String email, String password) async {
    try {
      final response = await _httpClient.requestWithRetry(
        () => _httpClient.dio.post(
          ApiEndpoints.login, // Menggunakan endpoint yang sudah didefinisikan
          data: {
            'email': email,
            'password': password,
          },
        ),
        endpoint: 'Login', // Untuk logging yang lebih jelas
      );

      return response.data;
    } catch (e) {
      print('❌ Login failed: $e');
      rethrow;
    }
  }

  /// Contoh: Get doctors list dengan parameter query
  Future<List<dynamic>> getDoctors({
    int page = 1,
    int limit = 10,
    String? specialty,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'page': page,
        'limit': limit,
        if (specialty != null) 'specialty': specialty,
      };

      final response = await _httpClient.requestWithRetry(
        () => _httpClient.dio.get(
          ApiEndpoints.doctors, // Endpoint yang bersih dan terorganisir
          queryParameters: queryParams,
        ),
        endpoint: 'Get Doctors',
        checkHealth: true, // Enable health check untuk endpoint ini
      );

      return response.data['data'] ?? [];
    } catch (e) {
      print('❌ Failed to get doctors: $e');
      rethrow;
    }
  }

  /// Contoh: Get doctor by ID dengan dynamic endpoint
  Future<Map<String, dynamic>?> getDoctorById(String doctorId) async {
    try {
      final response = await _httpClient.requestWithRetry(
        () => _httpClient.dio.get(
          ApiEndpoints.doctorById(doctorId), // Dynamic endpoint
        ),
        endpoint: 'Get Doctor Detail',
      );

      return response.data;
    } catch (e) {
      print('❌ Failed to get doctor by ID: $e');
      rethrow;
    }
  }

  /// Contoh: Create appointment dengan custom retry
  Future<Map<String, dynamic>?> createAppointment({
    required String doctorId,
    required String patientId,
    required DateTime appointmentDate,
    String? notes,
  }) async {
    try {
      final response = await _httpClient.requestWithRetry(
        () => _httpClient.dio.post(
          ApiEndpoints.createAppointment,
          data: {
            'doctor_id': doctorId,
            'patient_id': patientId,
            'appointment_date': appointmentDate.toIso8601String(),
            if (notes != null) 'notes': notes,
          },
        ),
        endpoint: 'Create Appointment',
        customMaxRetries: 3, // Custom retry count untuk operasi penting
      );

      return response.data;
    } catch (e) {
      print('❌ Failed to create appointment: $e');
      rethrow;
    }
  }

  /// Contoh: Health check untuk monitoring
  Future<bool> checkServerHealth() async {
    try {
      final response = await _httpClient.requestWithRetry(
        () => _httpClient.dio.get(ApiEndpoints.healthCheck),
        endpoint: 'Health Check',
        checkHealth:
            false, // Tidak perlu health check untuk health check itu sendiri
        customMaxRetries: 1, // Cukup 1 kali retry untuk health check
      );

      return response.statusCode == 200;
    } catch (e) {
      print('❌ Health check failed: $e');
      return false;
    }
  }

  /// Utility: Get current configuration info (untuk debugging)
  Map<String, dynamic> getConfigInfo() {
    return {
      'baseUrl': _config.baseUrl,
      'environment': _config.environment,
      'apiTimeout': _config.apiTimeout,
      'maxRetries': _config.maxRetries,
      'enableLogging': _config.enableLogging,
      'enableRetryMechanism': _config.enableRetryMechanism,
      'isDevelopment': _config.isDevelopment,
      'isProduction': _config.isProduction,
    };
  }

  /// Utility: Switch environment secara runtime (untuk testing)
  Future<void> switchEnvironment(String environment) async {
    try {
      await _config.reload(environment: environment);
      await _httpClient.initialize(); // Re-initialize dengan config baru
      print('✅ Successfully switched to $environment environment');
    } catch (e) {
      print('❌ Failed to switch environment: $e');
      rethrow;
    }
  }

  /// Utility: Test all endpoints availability
  Future<Map<String, bool>> testEndpointsAvailability() async {
    final results = <String, bool>{};
    final endpoints = ApiEndpoints.getAllEndpoints();

    for (final entry in endpoints.entries) {
      try {
        // Simple HEAD request untuk test endpoint availability
        await _httpClient.dio.head(entry.value).timeout(
              Duration(milliseconds: 5000), // Short timeout untuk testing
            );
        results[entry.key] = true;
      } catch (e) {
        results[entry.key] = false;
      }
    }

    return results;
  }
}
