import 'dart:io';
import 'package:http/http.dart' as http;

class NetworkService {
  /// Check if the device has internet connectivity
  static Future<bool> hasInternetConnection() async {
    try {
      final result = await InternetAddress.lookup('google.com')
          .timeout(const Duration(seconds: 5));
      
      if (result.isNotEmpty && result[0].rawAddress.isNotEmpty) {
        return true;
      }
      return false;
    } catch (e) {
      print('❌ No internet connection: $e');
      return false;
    }
  }
  
  /// Test if a specific URL is reachable
  static Future<bool> isUrlReachable(String url) async {
    try {
      final response = await http.get(
        Uri.parse(url),
        headers: {'Connection': 'Keep-Alive'},
      ).timeout(const Duration(seconds: 10));
      
      return response.statusCode == 200;
    } catch (e) {
      print('❌ URL not reachable: $url - $e');
      return false;
    }
  }
  
  /// Get network status information
  static Future<Map<String, dynamic>> getNetworkStatus() async {
    final hasInternet = await hasInternetConnection();
    
    return {
      'hasInternet': hasInternet,
      'timestamp': DateTime.now().toIso8601String(),
      'platform': Platform.operatingSystem,
    };
  }
}
