import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import 'http_client.dart';

class HealthService {
  static final HealthService _instance = HealthService._internal();
  factory HealthService() => _instance;
  HealthService._internal();

  final Logger _logger = Logger();
  final Dio _dio = HttpClient().dio;

  /// Check if server is ready and responding
  Future<bool> isServerReady() async {
    try {
      final response = await _dio.get(
        '/health',
        options: Options(
          sendTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
        ),
      );

      bool isReady = response.statusCode == 200;
      _logger.d('Server health check: ${isReady ? "READY" : "NOT READY"}');
      return isReady;
    } catch (e) {
      _logger.w('Server health check failed: $e');
      return false;
    }
  }

  /// Wait for server to be ready with timeout
  Future<void> waitForServerReady({
    Duration maxWait = const Duration(minutes: 3),
    Duration checkInterval = const Duration(seconds: 5),
    Function(Duration)? onWaiting,
  }) async {
    final stopwatch = Stopwatch()..start();

    _logger.i('Waiting for server to be ready...');

    while (stopwatch.elapsed < maxWait) {
      if (await isServerReady()) {
        _logger.i('Server ready in ${stopwatch.elapsed.inSeconds}s');
        return;
      }

      onWaiting?.call(stopwatch.elapsed);
      _logger.d('Server not ready, waiting... ${stopwatch.elapsed.inSeconds}s');

      await Future.delayed(checkInterval);
    }

    throw Exception(
        'Server tidak siap dalam ${maxWait.inSeconds} detik. Mungkin sedang cold start dari Railway.');
  }

  /// Smart server check with Railway-specific handling
  Future<ServerStatus> checkServerStatus() async {
    try {
      final response = await _dio.get(
        '/health',
        options: Options(
          sendTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 15),
        ),
      );

      if (response.statusCode == 200) {
        return ServerStatus.ready;
      } else {
        return ServerStatus.error;
      }
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        return ServerStatus.coldStart; // Railway cold start
      } else if (e.type == DioExceptionType.connectionError) {
        return ServerStatus.offline;
      } else {
        return ServerStatus.error;
      }
    } catch (e) {
      _logger.e('Unexpected error in server status check: $e');
      return ServerStatus.error;
    }
  }
}

enum ServerStatus {
  ready,
  coldStart,
  offline,
  error,
}

extension ServerStatusExtension on ServerStatus {
  String get message {
    switch (this) {
      case ServerStatus.ready:
        return 'Server siap';
      case ServerStatus.coldStart:
        return 'Server sedang bangun (Railway cold start)';
      case ServerStatus.offline:
        return 'Server tidak dapat dijangkau';
      case ServerStatus.error:
        return 'Terjadi kesalahan server';
    }
  }

  String get userMessage {
    switch (this) {
      case ServerStatus.ready:
        return 'Koneksi berhasil';
      case ServerStatus.coldStart:
        return 'Server sedang bangun, mohon tunggu sebentar...';
      case ServerStatus.offline:
        return 'Tidak ada koneksi internet atau server sedang maintenance';
      case ServerStatus.error:
        return 'Terjadi kesalahan, silakan coba lagi';
    }
  }
}
