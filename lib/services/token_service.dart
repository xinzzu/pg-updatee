import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:logger/logger.dart';
import '../config/app_config.dart';
import '../config/api_endpoints.dart';

class TokenService {
  static final TokenService _instance = TokenService._internal();
  factory TokenService() => _instance;
  TokenService._internal();

  late final Logger _logger;
  late final AppConfig _config;

  /// Initialize TokenService dengan configuration
  Future<void> initialize() async {
    _config = AppConfig();
    _logger = Logger(
        level: _config.enableLogging
            ? (_config.enableDebugMode ? Level.debug : Level.info)
            : Level.error);

    if (_config.enableDebugMode) {
      _logger
          .d('🔧 TokenService initialized with base URL: ${_config.baseUrl}');
    }
  }

  // Simpan access token dan refresh token
  Future<void> saveTokens({
    required String accessToken,
    String? refreshToken,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('access_token', accessToken);

      if (refreshToken != null) {
        await prefs.setString('refresh_token', refreshToken);
      }

      if (_config.enableLogging) {
        _logger.i('✅ Tokens saved successfully');
      }
    } catch (e) {
      _logger.e('❌ Error saving tokens: $e');
    }
  }

  // Ambil access token
  Future<String?> getAccessToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString('access_token');
    } catch (e) {
      _logger.e('Error getting access token: $e');
      return null;
    }
  }

  // Ambil refresh token
  Future<String?> getRefreshToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString('refresh_token');
    } catch (e) {
      _logger.e('Error getting refresh token: $e');
      return null;
    }
  }

  // Hapus semua token
  Future<void> clearTokens() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('access_token');
      await prefs.remove('refresh_token');
      await prefs.remove(
          'token'); // hapus juga token lama untuk backward compatibility

      if (_config.enableLogging) {
        _logger.i('✅ All tokens cleared');
      }
    } catch (e) {
      _logger.e('❌ Error clearing tokens: $e');
    }
  }

  // Refresh access token menggunakan refresh token
  Future<String?> refreshAccessToken() async {
    try {
      final refreshToken = await getRefreshToken();

      if (refreshToken == null) {
        _logger.w('No refresh token available');
        return null;
      }

      final dio = Dio();
      dio.options.baseUrl = _config.baseUrl;
      dio.options.connectTimeout = _config.apiTimeoutDuration;
      dio.options.receiveTimeout = _config.apiTimeoutDuration;

      final response = await dio.post(
        ApiEndpoints
            .refreshToken, // Menggunakan endpoint yang sudah didefinisikan
        data: {'refresh_token': refreshToken},
        options: Options(
          headers: {'Content-Type': 'application/json'},
        ),
      );

      if (response.statusCode == 200 && response.data['meta']['success']) {
        final newAccessToken = response.data['data']['access_token'];
        final newRefreshToken = response.data['data']['refresh_token'];

        // Simpan token baru
        await saveTokens(
          accessToken: newAccessToken,
          refreshToken: newRefreshToken,
        );

        if (_config.enableLogging) {
          _logger.i('✅ Access token refreshed successfully');
        }
        return newAccessToken;
      } else {
        _logger.e('❌ Failed to refresh token: ${response.data}');
        return null;
      }
    } catch (e) {
      _logger.e('❌ Error refreshing token: $e');
      return null;
    }
  }

  // Cek apakah token ada (untuk backward compatibility)
  Future<bool> hasToken() async {
    final accessToken = await getAccessToken();
    final oldToken = await _getOldToken();
    return accessToken != null || oldToken != null;
  }

  // Ambil token lama (untuk backward compatibility)
  Future<String?> _getOldToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString('token');
    } catch (e) {
      return null;
    }
  }

  // Migrasi token lama ke format baru
  Future<void> migrateOldToken() async {
    final oldToken = await _getOldToken();
    if (oldToken != null) {
      await saveTokens(accessToken: oldToken);

      // Hapus token lama
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('token');

      if (_config.enableLogging) {
        _logger.i('✅ Old token migrated to new format');
      }
    }
  }

  // Logout dari server dan clear tokens
  Future<void> logoutFromServer() async {
    try {
      final accessToken = await getAccessToken();

      if (accessToken != null) {
        final dio = Dio();
        dio.options.baseUrl = _config.baseUrl;
        dio.options.connectTimeout = _config.apiTimeoutDuration;
        dio.options.receiveTimeout = _config.apiTimeoutDuration;

        await dio.post(
          ApiEndpoints.logout, // Menggunakan endpoint yang sudah didefinisikan
          options: Options(
            headers: {
              'Authorization': 'Bearer $accessToken',
              'Content-Type': 'application/json'
            },
          ),
        );

        if (_config.enableLogging) {
          _logger.i('✅ Logged out from server successfully');
        }
      }

      // Clear local tokens
      await clearTokens();
    } catch (e) {
      _logger.e('❌ Error logging out from server: $e');
      // Tetap clear local tokens meskipun server error
      await clearTokens();
    }
  }
}
