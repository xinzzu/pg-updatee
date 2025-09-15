import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:logger/logger.dart';
import 'package:pgcard/models/medical_record/medical_record_model.dart';
import 'package:pgcard/services/http_client.dart';

class MedicalRecordService {
  final HttpClient _httpClient = HttpClient();
  final Logger _logger = Logger();

  final String _baseUrl = 'https://web-production-5c9b2.up.railway.app/api';

  Future<MedicalRecord?> getMedicalRecord() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');

      if (token == null) {
        _logger.e('No token found for medical record.');
        return null;
      }

      final response = await _httpClient.requestWithRetry(
        () => _httpClient.dio.get(
          '$_baseUrl/medical-record',
          options: Options(
            headers: {
              'Authorization': 'Bearer $token',
              'Content-Type': 'application/json',
            },
          ),
        ),
      );

      if (response.statusCode == 200) {
        final success = response.data['meta']['success'];
        if (success) {
          _logger.i('Medical record data retrieved successfully');
          return MedicalRecord.fromJson(response.data['data']);
        } else {
          _logger.e(
              'Failed to retrieve medical record data: ${response.data['meta']['message']}');
          return null;
        }
      } else {
        _logger.e(
            'Unexpected status code for medical record: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      _logger.e('Error during fetching medical record data: $e');
      return null;
    }
  }

  Future<String?> generateQRToken({int expirationMinutes = 120}) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');

      if (token == null) {
        _logger.e('No token found for QR generation.');
        return null;
      }

      final response = await _httpClient.requestWithRetry(
        () => _httpClient.dio.post(
          '$_baseUrl/generate-qr-token',
          data: {
            'expiration_minutes': expirationMinutes,
          },
          options: Options(
            headers: {
              'Authorization': 'Bearer $token',
              'Content-Type': 'application/json',
            },
          ),
        ),
      );

      if (response.statusCode == 200) {
        final success = response.data['meta']['success'];
        if (success) {
          _logger.i('QR token generated successfully');
          return response.data['data']['qr_url'];
        } else {
          _logger.e(
              'Failed to generate QR token: ${response.data['meta']['message']}');
          return null;
        }
      } else {
        _logger.e(
            'Unexpected status code for QR generation: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      _logger.e('Error during QR token generation: $e');
      return null;
    }
  }
}
