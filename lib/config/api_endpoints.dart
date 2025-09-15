/// API Endpoints constants yang terorganisir dengan baik
/// Semua endpoint dikelola terpusat untuk memudahkan maintenance
class ApiEndpoints {
  // Base endpoints
  static const String _auth = '/auth';
  static const String _patient = '/patient';
  static const String _doctor = '/doctor';
  static const String _appointment = '/appointment';
  static const String _health = '/health';

  // === AUTH ENDPOINTS ===

  /// Login endpoint
  static const String login = '$_auth/login';

  /// Register endpoint
  static const String register = '$_auth/register';

  /// Logout endpoint
  static const String logout = '$_auth/logout';

  /// Refresh token endpoint
  static const String refreshToken = '$_auth/refresh';

  /// Forgot password endpoint
  static const String forgotPassword = '$_auth/forgot-password';

  /// Reset password endpoint
  static const String resetPassword = '$_auth/reset-password';

  // === PATIENT ENDPOINTS ===

  /// Get patient profile
  static const String patientProfile = _patient;

  /// Update patient profile
  static const String updatePatientProfile = _patient;

  /// Get patient medical history
  static const String patientMedicalHistory = '$_patient/medical-history';

  /// Get patient appointments
  static const String patientAppointments = '$_patient/appointments';

  // === DOCTOR ENDPOINTS ===

  /// Get all doctors
  static const String doctors = _doctor;

  /// Get doctor by ID
  static String doctorById(String id) => '$_doctor/$id';

  /// Get doctor profile
  static const String doctorProfile = '$_doctor/profile';

  /// Get doctor schedule
  static String doctorSchedule(String id) => '$_doctor/$id/schedule';

  /// Get doctor appointments
  static String doctorAppointments(String id) => '$_doctor/$id/appointments';

  // === APPOINTMENT ENDPOINTS ===

  /// Create new appointment
  static const String createAppointment = _appointment;

  /// Get appointment by ID
  static String appointmentById(String id) => '$_appointment/$id';

  /// Update appointment
  static String updateAppointment(String id) => '$_appointment/$id';

  /// Cancel appointment
  static String cancelAppointment(String id) => '$_appointment/$id/cancel';

  /// Get appointment history
  static const String appointmentHistory = '$_appointment/history';

  // === HEALTH CHECK ENDPOINTS ===

  /// Health check endpoint
  static const String healthCheck = _health;

  /// Server status endpoint
  static const String serverStatus = '$_health/status';

  /// Database health endpoint
  static const String databaseHealth = '$_health/database';

  // === UTILITY METHODS ===

  /// Get all endpoints sebagai Map untuk debugging
  static Map<String, String> getAllEndpoints() {
    return {
      // Auth
      'login': login,
      'register': register,
      'logout': logout,
      'refreshToken': refreshToken,
      'forgotPassword': forgotPassword,
      'resetPassword': resetPassword,

      // Patient
      'patientProfile': patientProfile,
      'updatePatientProfile': updatePatientProfile,
      'patientMedicalHistory': patientMedicalHistory,
      'patientAppointments': patientAppointments,

      // Doctor
      'doctors': doctors,
      'doctorProfile': doctorProfile,

      // Appointment
      'createAppointment': createAppointment,
      'appointmentHistory': appointmentHistory,

      // Health
      'healthCheck': healthCheck,
      'serverStatus': serverStatus,
      'databaseHealth': databaseHealth,
    };
  }

  /// Get endpoint berdasarkan kategori
  static Map<String, String> getEndpointsByCategory(String category) {
    final allEndpoints = getAllEndpoints();

    switch (category.toLowerCase()) {
      case 'auth':
        return Map.fromEntries(allEndpoints.entries.where((entry) => [
              'login',
              'register',
              'logout',
              'refreshToken',
              'forgotPassword',
              'resetPassword'
            ].contains(entry.key)));

      case 'patient':
        return Map.fromEntries(allEndpoints.entries
            .where((entry) => entry.key.startsWith('patient')));

      case 'doctor':
        return Map.fromEntries(allEndpoints.entries
            .where((entry) => entry.key.startsWith('doctor')));

      case 'appointment':
        return Map.fromEntries(allEndpoints.entries
            .where((entry) => entry.key.toLowerCase().contains('appointment')));

      case 'health':
        return Map.fromEntries(allEndpoints.entries
            .where((entry) => entry.key.toLowerCase().contains('health')));

      default:
        return {};
    }
  }

  /// Validate apakah endpoint tertentu ada
  static bool isValidEndpoint(String endpoint) {
    return getAllEndpoints().containsValue(endpoint);
  }

  /// Get endpoint description untuk debugging
  static String getEndpointDescription(String endpoint) {
    final descriptions = {
      login: 'User authentication login',
      register: 'User registration',
      logout: 'User logout',
      refreshToken: 'Refresh authentication token',
      forgotPassword: 'Request password reset',
      resetPassword: 'Reset user password',
      patientProfile: 'Get/Update patient profile',
      patientMedicalHistory: 'Get patient medical history',
      patientAppointments: 'Get patient appointments',
      doctors: 'Get all doctors list',
      doctorProfile: 'Get doctor profile',
      createAppointment: 'Create new appointment',
      appointmentHistory: 'Get appointment history',
      healthCheck: 'Server health check',
      serverStatus: 'Server status information',
      databaseHealth: 'Database connectivity check',
    };

    return descriptions[endpoint] ?? 'Unknown endpoint';
  }
}
