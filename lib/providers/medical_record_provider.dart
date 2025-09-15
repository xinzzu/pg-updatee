import 'package:flutter/material.dart';
import 'package:pgcard/models/medical_record/medical_record_model.dart'; // Import model
import 'package:pgcard/services/medical_record_service.dart'; // Import service

class MedicalRecordProvider with ChangeNotifier {
  MedicalRecord? _medicalRecord;
  bool _isLoading = false;
  String? _qrUrl;
  bool _isGeneratingQR = false;

  MedicalRecord? get medicalRecord => _medicalRecord;
  bool get isLoading => _isLoading;
  String? get qrUrl => _qrUrl;
  bool get isGeneratingQR => _isGeneratingQR;

  Future<void> fetchMedicalRecordData() async {
    _isLoading = true;
    notifyListeners();

    try {
      MedicalRecordService service = MedicalRecordService();
      _medicalRecord = await service.getMedicalRecord();

      if (_medicalRecord == null) {
        throw Exception('Failed to load medical record data');
      }
    } catch (e) {
      _medicalRecord = null;
      debugPrint('Error fetching medical record: $e');
      // Anda bisa menambahkan pesan error ke UI jika diperlukan
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> generateQRToken({int expirationMinutes = 120}) async {
    _isGeneratingQR = true;
    notifyListeners();

    try {
      MedicalRecordService service = MedicalRecordService();
      _qrUrl =
          await service.generateQRToken(expirationMinutes: expirationMinutes);

      if (_qrUrl == null) {
        throw Exception('Failed to generate QR token');
      }
    } catch (e) {
      _qrUrl = null;
      debugPrint('Error generating QR token: $e');
    } finally {
      _isGeneratingQR = false;
      notifyListeners();
    }
  }
}
