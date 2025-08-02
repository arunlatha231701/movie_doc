class AppConstants {
  static const String apiKey = '35882e11';
  static const String baseUrl = 'https://omdbapi.com/';
  static const String searchEndpoint = '?s=';
  static const String detailEndpoint = '?i=';
  static const String apiKeyParam = '&apikey=';
  static const Duration apiTimeout = Duration(seconds: 15);
  static const Duration cacheDuration = Duration(days: 1);
}