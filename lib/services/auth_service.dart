import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:logger/logger.dart';
import '../config/api_endpoints.dart';
import 'http_client.dart';
import 'token_service.dart';

class AuthService {
  final HttpClient _httpClient = HttpClient();
  final Logger _logger = Logger();
  final TokenService _tokenService = TokenService();

  Future<Map<String, dynamic>> login(String rm, String password) async {
    try {
      print('Payload: $rm, $password');
      final response = await _httpClient.requestWithRetry(
        () => _httpClient.dio.post(
          ApiEndpoints.login, // Menggunakan endpoint yang sudah didefinisikan
          data: {
            'medical_record_number': rm,
            'password': password,
          },
        ),
        endpoint: 'Login', // Untuk logging yang lebih jelas
      );

      print('Response: ${response.data}');

      if (response.statusCode == 200) {
        final success = response.data['meta']['success'];
        final message = response.data['meta']['message'] ?? 'Login failed';

        if (success) {
          final accessToken = response.data['data']?['access_token'];
          final refreshToken = response.data['data']?['refresh_token'];

          if (accessToken != null) {
            // Gunakan TokenService untuk menyimpan token
            await _tokenService.saveTokens(
              accessToken: accessToken,
              refreshToken: refreshToken,
            );

            // Backward compatibility - simpan juga di 'token' key
            SharedPreferences prefs = await SharedPreferences.getInstance();
            await prefs.setString('token', accessToken);

            _logger.i('Login successful, tokens saved.');
            return {'success': true, 'data': accessToken};
          } else {
            _logger.e('Access token is null');
            return {'success': false, 'message': 'Access token not found'};
          }
        } else {
          _logger.e('Login error: $message');
          return {'success': false, 'message': message};
        }
      } else {
        _logger.e('Unexpected status code: ${response.statusCode}');
        return {'success': false, 'message': 'Unexpected error occurred'};
      }
    } catch (e) {
      _logger.e('Error during login: $e');
      return {'success': false, 'message': 'An error occurred: $e'};
    }
  }

  Future<void> logout() async {
    try {
      // Logout dari server dan clear tokens
      await _tokenService.logoutFromServer();

      _logger.i('Logout successful');
    } catch (e) {
      _logger.e('Logout error: $e');
      throw Exception('Logout failed: $e');
    }
  }

  Future<String?> getAuthToken() async {
    // Coba ambil access token baru dulu, kalau tidak ada ambil token lama
    String? token = await _tokenService.getAccessToken();
    if (token != null) return token;

    // Fallback ke token lama untuk backward compatibility
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  Future<bool> validateToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('token');

    if (token == null) {
      return false;
    }

    try {
      final response = await _httpClient.requestWithRetry(
        () => _httpClient.dio.get('/patient'),
      );

      if (response.statusCode == 200 &&
          response.data['meta']['success'] == true) {
        _logger.i('Token is valid.');
        return true;
      } else {
        _logger.w(
            'Token validation failed: Status ${response.statusCode}, Message: ${response.data['meta']['message']}');
        await logout();
        return false;
      }
    } on DioException catch (e) {
      _logger.e('Token validation DioError: ${e.message}');
      if (e.response?.statusCode == 401 || e.response?.statusCode == 403) {
        _logger.w('Token is unauthorized or forbidden. Logging out.');
        await logout();
      }
      return false;
    } catch (e) {
      _logger.e('Unexpected error during token validation: $e');
      return false;
    }
  }
}
