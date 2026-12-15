class AppConfig {
  // Set this to the deployed Laravel API base URL, including /api.
  // Example: https://api.example.com/api
  // Do not use localhost for FlutLab cloud preview.
  static const String apiBaseUrl = 'https://YOUR-LARAVEL-DOMAIN.com/api';
  static const Duration requestTimeout = Duration(seconds: 25);
}
