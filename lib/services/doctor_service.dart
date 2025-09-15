import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import '../models/doctor/doctor_model.dart';
import 'http_client.dart';

class DoctorService {
  final HttpClient _httpClient = HttpClient();
  final Logger _logger = Logger();

  Future<List<Doctor>> fetchDoctors() async {
    try {
      final response = await _httpClient.requestWithRetry(
        () => _httpClient.dio.get('/doctors'),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['data'];
        _logger.i('Berhasil mengambil data dokter');
        return data.map((json) => Doctor.fromJson(json)).toList();
      } else {
        _logger.e('Gagal mengambil data dokter: ${response.statusCode}');
        throw Exception('Gagal mengambil data dokter');
      }
    } catch (e) {
      _logger.e('Error saat mengambil data dokter: $e');
      throw Exception('Error saat mengambil data dokter: $e');
    }
  }
}
