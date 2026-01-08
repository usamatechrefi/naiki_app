
class ApiBase {
  static const String baseUrl = 'http://94.130.221.226:8083/api';
  
  // Optional: Add other base URLs here if needed (e.g. for image CDN, analytics)
  static const bool enableLogs = true;
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
}
