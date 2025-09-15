import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:logger/logger.dart';
import '../utils/auth_guard.dart';
import '../config/app_config.dart';
import 'health_service.dart';

class HttpClient {
  static final HttpClient _instance = HttpClient._internal();
  factory HttpClient() => _instance;
  HttpClient._internal();

  final Dio _dio = Dio();
  late final Logger _logger;
  late final AppConfig _config;

  /// Initialize HttpClient dengan configuration
  Future<void> initialize() async {
    _config = AppConfig();
    _logger = Logger(
        level: _config.enableLogging
            ? (_config.enableDebugMode ? Level.debug : Level.info)
            : Level.error);

    if (_config.enableDebugMode) {
      _logger.d('🔧 HttpClient initialized with config: ${_config.toMap()}');
    }
  }

  Dio get dio {
    // Gunakan konfigurasi dari AppConfig
    _dio.options.baseUrl = _config.baseUrl;
    _dio.options.connectTimeout = _config.apiTimeoutDuration;
    _dio.options.receiveTimeout = _config.apiTimeoutDuration;

    // Interceptor untuk menambahkan token otomatis
    _dio.interceptors.clear();
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Tambahkan token ke header jika ada
          final token = await _getToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          options.headers['Content-Type'] = 'application/json';

          if (_config.enableLogging) {
            _logger.d('📤 Request: ${options.method} ${options.path}');
            if (_config.enableDebugMode) {
              _logger.d('📤 Headers: ${options.headers}');
              _logger.d('📤 Data: ${options.data}');
            }
          }

          handler.next(options);
        },
        onResponse: (response, handler) {
          if (_config.enableLogging) {
            _logger
                .d('📥 Response: ${response.statusCode} ${response.realUri}');
            if (_config.enableDebugMode) {
              _logger.d('📥 Data: ${response.data}');
            }
          }
          handler.next(response);
        },
        onError: (error, handler) async {
          if (_config.enableLogging) {
            _logger.e('❌ HTTP Error: ${error.message}');
            if (_config.enableDebugMode) {
              _logger.e('❌ Error Details: ${error.response?.data}');
            }
          }

          // Jika token expired/unauthorized, logout otomatis
          if (error.response?.statusCode == 401 ||
              error.response?.statusCode == 403) {
            _logger.w('Token expired/unauthorized. Logging out...');
            await _removeToken();

            // Gunakan AuthGuard untuk logout dan redirect
            await AuthGuard.forceLogout(
                message: 'Sesi Anda telah berakhir. Silakan login kembali.');
          }

          handler.next(error);
        },
      ),
    );

    return _dio;
  }

  /// Smart API call with retry logic for Railway cold start
  Future<T> requestWithRetry<T>(
    Future<T> Function() apiCall, {
    String? endpoint,
    bool? checkHealth,
    int? customMaxRetries,
  }) async {
    // Gunakan konfigurasi dari AppConfig
    if (!_config.enableRetryMechanism) {
      // Jika retry disabled, langsung panggil API
      return await apiCall().timeout(_config.apiTimeoutDuration);
    }

    int retryCount = 0;
    Duration delay = const Duration(seconds: 2); // Initial delay
    final maxRetryAttempts = customMaxRetries ?? _config.maxRetries;
    final shouldCheckHealth = checkHealth ?? _config.enableHealthCheck;

    while (retryCount < maxRetryAttempts) {
      try {
        // Check server health first if requested
        if (shouldCheckHealth && retryCount == 0) {
          final serverStatus = await HealthService().checkServerStatus();
          if (serverStatus == ServerStatus.coldStart) {
            if (_config.enableLogging) {
              _logger.i('🔄 Server cold start detected, waiting for ready...');
            }
            await HealthService().waitForServerReady();
          }
        }

        return await apiCall().timeout(_config.apiTimeoutDuration);
      } catch (e) {
        retryCount++;

        if (retryCount >= maxRetryAttempts) {
          if (_config.enableLogging) {
            _logger.e('❌ API call failed after $maxRetryAttempts attempts: $e');
          }
          throw Exception(
              'Server tidak merespons setelah $maxRetryAttempts percobaan. ${_getErrorHint(e)}');
        }

        if (_config.enableLogging) {
          _logger.w(
              '⏳ Retry $retryCount/$maxRetryAttempts untuk $endpoint dalam ${delay.inSeconds}s - Error: $e');
        }

        await Future.delayed(delay);
        delay = Duration(
            seconds: (delay.inSeconds * 1.5).round()); // Exponential backoff
      }
    }

    throw Exception('Unexpected error in retry logic');
  }

  String _getErrorHint(dynamic error) {
    if (error.toString().contains('SocketException') ||
        error.toString().contains('HttpException')) {
      return 'Periksa koneksi internet Anda.';
    } else if (error.toString().contains('TimeoutException')) {
      return 'Server mungkin sedang cold start dari Railway.';
    } else {
      return 'Silakan coba lagi nanti.';
    }
  }

  Future<String?> _getToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString('token');
    } catch (e) {
      _logger.e('Error getting token: $e');
      return null;
    }
  }

  Future<void> _removeToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('token');
      _logger.i('Token removed');
    } catch (e) {
      _logger.e('Error removing token: $e');
    }
  }
}
