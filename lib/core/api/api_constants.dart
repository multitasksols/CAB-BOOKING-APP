class ApiConstants {
  ApiConstants._();

  /// Base URL
  static const String baseUrl = "https://your-domain.com/api";

  /// Timeouts
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);

  /// Headers
  static const String contentType = "application/json";
}
