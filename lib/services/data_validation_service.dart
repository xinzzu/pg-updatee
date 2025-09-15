import 'dart:async';
import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import 'http_client.dart';

class DataValidationService {
  static final DataValidationService _instance =
      DataValidationService._internal();
  factory DataValidationService() => _instance;
  DataValidationService._internal();

  final Dio _dio = HttpClient().dio;
  final Logger _logger = Logger();
  Timer? _refreshTimer;

  // Callback untuk handle data expired
  Function(String message)? onDataExpired;

  // Start auto-refresh untuk cek validitas data
  void startAutoRefresh({
    required String patientId,
    Duration interval = const Duration(seconds: 30),
    required Function(String) onExpired,
  }) {
    onDataExpired = onExpired;

    _refreshTimer = Timer.periodic(interval, (timer) {
      _checkDataValidity(patientId);
    });

    _logger.i('Auto-refresh started for patient $patientId');
  }

  // Stop auto-refresh
  void stopAutoRefresh() {
    _refreshTimer?.cancel();
    _refreshTimer = null;
    onDataExpired = null;
    _logger.i('Auto-refresh stopped');
  }

  // Check apakah data masih valid (QR creator masih login)
  Future<void> _checkDataValidity(String patientId) async {
    try {
      final response = await _dio.get('/patients/$patientId');

      if (response.statusCode == 200) {
        final success = response.data['meta']['success'];
        if (!success) {
          _handleDataExpired('Data no longer accessible');
        }
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 401 || e.response?.statusCode == 403) {
        _handleDataExpired('QR code creator has logged out');
      } else if (e.response?.statusCode == 404) {
        _handleDataExpired('Patient data not found');
      }
    } catch (e) {
      _logger.e('Error checking data validity: $e');
    }
  }

  // Handle saat data expired
  void _handleDataExpired(String message) {
    _logger.w('Data expired: $message');
    stopAutoRefresh();

    if (onDataExpired != null) {
      onDataExpired!(message);
    }
  }

  // Manual check data validity
  Future<bool> isDataValid(String patientId) async {
    try {
      final response = await _dio.get('/patients/$patientId');

      if (response.statusCode == 200) {
        return response.data['meta']['success'] == true;
      }
      return false;
    } on DioException catch (e) {
      if (e.response?.statusCode == 401 ||
          e.response?.statusCode == 403 ||
          e.response?.statusCode == 404) {
        return false;
      }
      throw e;
    }
  }

  // Refresh data dengan validasi
  Future<Map<String, dynamic>?> refreshPatientData(String patientId) async {
    try {
      final response = await _dio.get('/patients/$patientId');

      if (response.statusCode == 200 && response.data['meta']['success']) {
        _logger.i('Patient data refreshed successfully');
        return response.data;
      } else {
        _handleDataExpired(
            response.data['meta']['message'] ?? 'Data no longer accessible');
        return null;
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 401 || e.response?.statusCode == 403) {
        _handleDataExpired('QR code creator has logged out');
      } else if (e.response?.statusCode == 404) {
        _handleDataExpired('Patient data not found');
      }
      return null;
    }
  }
}
