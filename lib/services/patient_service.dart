import 'package:dio/dio.dart';
import '../models/patients/patient_model.dart';
import 'package:logger/logger.dart';
import 'http_client.dart';
import 'data_validation_service.dart';

class PatientService {
  final HttpClient _httpClient = HttpClient();
  final Logger _logger = Logger();
  final DataValidationService _validationService = DataValidationService();

  Future<Patient?> getPatientData() async {
    try {
      final response = await _httpClient.requestWithRetry(
        () => _httpClient.dio.get('/patient'),
      );

      if (response.statusCode == 200) {
        _logger.i('Patient data retrieved successfully');
        return Patient.fromJson(response.data['data']);
      } else {
        _logger.e('Failed to retrieve patient data: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      _logger.e('Error during fetching patient data: $e');
      return null;
    }
  }

  // Get patient by ID dengan validasi
  Future<Patient?> getPatientById(String patientId) async {
    try {
      final response = await _httpClient.requestWithRetry(
        () => _httpClient.dio.get('/patients/$patientId'),
      );

      if (response.statusCode == 200 && response.data['meta']['success']) {
        _logger.i('Patient data retrieved successfully');
        return Patient.fromJson(response.data['data']);
      } else {
        _logger.e('Failed to retrieve patient data: ${response.statusCode}');
        return null;
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 401 || e.response?.statusCode == 403) {
        _logger
            .w('Patient data access denied - QR creator may have logged out');
        throw Exception('Access denied: QR code creator has logged out');
      } else if (e.response?.statusCode == 404) {
        _logger.w('Patient not found');
        throw Exception('Patient data not found');
      }
      throw Exception('Error fetching patient data: ${e.message}');
    }
  }

  // Refresh patient data dengan validasi
  Future<Patient?> refreshPatientData(String patientId) async {
    try {
      final responseData =
          await _validationService.refreshPatientData(patientId);

      if (responseData != null && responseData['meta']['success']) {
        return Patient.fromJson(responseData['data']);
      }
      return null;
    } catch (e) {
      _logger.e('Error refreshing patient data: $e');
      return null;
    }
  }
}
