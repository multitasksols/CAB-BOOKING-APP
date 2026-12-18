class ApiConstants {
  ApiConstants._();

  /// Base URL
  static const String baseUrl = "https://sydneysilvertaxicabs.com.au/api";

  /// Timeouts
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);

  /// Headers
  static const String contentType = "application/json";

  /// Google Maps proxy (backend calls Google APIs)
  static const String mapsDirections = "/maps/directions";
  static const String mapsGeocode = "/maps/geocode";
  static const String mapsReverseGeocode = "/maps/reverse-geocode";
  static const String mapsPlacesSearch = "/maps/places/search";
}
