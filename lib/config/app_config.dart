import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:logger/logger.dart';

/// Configuration class untuk mengelola semua environment variables
/// dan API endpoints dengan cara yang bersih dan terorganisir
class AppConfig {
  static final AppConfig _instance = AppConfig._internal();
  factory AppConfig() => _instance;
  AppConfig._internal();

  static final Logger _logger = Logger();

  // Private variables untuk menyimpan konfigurasi
  String? _baseUrl;
  int? _apiTimeout;
  int? _maxRetries;
  String? _environment;
  bool? _enableLogging;
  bool? _enableDebugMode;
  int? _coldStartTimeout;
  int? _tokenRefreshThreshold;
  bool? _enableRetryMechanism;
  bool? _enableHealthCheck;

  /// Initialize configuration dari .env file
  static Future<void> initialize({String? environment}) async {
    try {
      String envFile = '.env';

      // Pilih file environment berdasarkan parameter, dart-define, atau default
      final dartDefineEnv = const String.fromEnvironment('ENV');
      final selectedEnv = environment ?? dartDefineEnv;

      if (selectedEnv.isNotEmpty) {
        envFile = '.env.$selectedEnv';
      }

      await dotenv.load(fileName: envFile);
      _logger.i('✅ Configuration loaded from $envFile');

      // Log konfigurasi yang dimuat (hanya di development)
      if (AppConfig().enableDebugMode) {
        _logger.d('🔧 Current Configuration:');
        _logger.d('   Environment File: $envFile');
        _logger.d('   Base URL: ${AppConfig().baseUrl}');
        _logger.d('   Environment: ${AppConfig().environment}');
        _logger.d('   API Timeout: ${AppConfig().apiTimeout}ms');
        _logger.d('   Max Retries: ${AppConfig().maxRetries}');
        _logger.d('   Enable Logging: ${AppConfig().enableLogging}');
        _logger.d('   Enable Debug: ${AppConfig().enableDebugMode}');
      }
    } catch (e) {
      _logger.e('❌ Failed to load environment configuration: $e');
      // Fallback ke default configuration
      await _setDefaultConfig();
    }
  }

  /// Set default configuration jika .env gagal dimuat
  static Future<void> _setDefaultConfig() async {
    _logger.w('⚠️ Using default configuration');
    // Bisa di-customize sesuai kebutuhan default
  }

  // Getter untuk semua konfigurasi dengan fallback values

  /// Base URL untuk API
  String get baseUrl {
    _baseUrl ??= dotenv.env['API_BASE_URL'] ??
        'https://web-production-5c9b2.up.railway.app/api';
    return _baseUrl!;
  }

  /// Timeout untuk API calls dalam milliseconds
  int get apiTimeout {
    _apiTimeout ??= int.tryParse(dotenv.env['API_TIMEOUT'] ?? '30000') ?? 30000;
    return _apiTimeout!;
  }

  /// Maximum retry attempts untuk failed requests
  int get maxRetries {
    _maxRetries ??= int.tryParse(dotenv.env['API_MAX_RETRIES'] ?? '5') ?? 5;
    return _maxRetries!;
  }

  /// Current environment (development/staging/production)
  String get environment {
    _environment ??= dotenv.env['ENVIRONMENT'] ?? 'development';
    return _environment!;
  }

  /// Enable/disable logging
  bool get enableLogging {
    _enableLogging ??= dotenv.env['ENABLE_LOGGING']?.toLowerCase() == 'true';
    return _enableLogging ?? true;
  }

  /// Enable/disable debug mode
  bool get enableDebugMode {
    _enableDebugMode ??=
        dotenv.env['ENABLE_DEBUG_MODE']?.toLowerCase() == 'true';
    return _enableDebugMode ?? false;
  }

  /// Cold start timeout untuk Railway
  int get coldStartTimeout {
    _coldStartTimeout ??=
        int.tryParse(dotenv.env['RAILWAY_COLD_START_TIMEOUT'] ?? '60000') ??
            60000;
    return _coldStartTimeout!;
  }

  /// Token refresh threshold dalam detik
  int get tokenRefreshThreshold {
    _tokenRefreshThreshold ??=
        int.tryParse(dotenv.env['TOKEN_REFRESH_THRESHOLD'] ?? '300') ?? 300;
    return _tokenRefreshThreshold!;
  }

  /// Enable/disable retry mechanism
  bool get enableRetryMechanism {
    _enableRetryMechanism ??=
        dotenv.env['ENABLE_RETRY_MECHANISM']?.toLowerCase() == 'true';
    return _enableRetryMechanism ?? true;
  }

  /// Enable/disable health check
  bool get enableHealthCheck {
    _enableHealthCheck ??=
        dotenv.env['ENABLE_HEALTH_CHECK']?.toLowerCase() == 'true';
    return _enableHealthCheck ?? true;
  }

  // Utility methods

  /// Check apakah aplikasi berjalan dalam development mode
  bool get isDevelopment => environment == 'development';

  /// Check apakah aplikasi berjalan dalam production mode
  bool get isProduction => environment == 'production';

  /// Check apakah aplikasi berjalan dalam staging mode
  bool get isStaging => environment == 'staging';

  /// Get Duration object untuk API timeout
  Duration get apiTimeoutDuration => Duration(milliseconds: apiTimeout);

  /// Get Duration object untuk cold start timeout
  Duration get coldStartTimeoutDuration =>
      Duration(milliseconds: coldStartTimeout);

  /// Reload configuration (berguna untuk testing atau dynamic config changes)
  Future<void> reload({String? environment}) async {
    // Reset semua cached values
    _baseUrl = null;
    _apiTimeout = null;
    _maxRetries = null;
    _environment = null;
    _enableLogging = null;
    _enableDebugMode = null;
    _coldStartTimeout = null;
    _tokenRefreshThreshold = null;
    _enableRetryMechanism = null;
    _enableHealthCheck = null;

    // Reload dari file
    await initialize(environment: environment);
  }

  /// Get all configuration sebagai Map (untuk debugging)
  Map<String, dynamic> toMap() {
    return {
      'baseUrl': baseUrl,
      'apiTimeout': apiTimeout,
      'maxRetries': maxRetries,
      'environment': environment,
      'enableLogging': enableLogging,
      'enableDebugMode': enableDebugMode,
      'coldStartTimeout': coldStartTimeout,
      'tokenRefreshThreshold': tokenRefreshThreshold,
      'enableRetryMechanism': enableRetryMechanism,
      'enableHealthCheck': enableHealthCheck,
    };
  }

  @override
  String toString() {
    return 'AppConfig(${toMap()})';
  }
}
