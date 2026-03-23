import 'package:http/http.dart' as http;
import '../storage/secure_storage_service.dart';
import '../api_endpoint.dart';

class AuthService {
  /// Logout user by calling backend API and clearing local storage
  static Future<void> logout() async {
    try {
      // Get access token
      final accessToken = await SecureStorageService.readAccessToken();

      if (accessToken != null) {
        // Call logout endpoint to mark session as logged out in backend
        final url = Uri.parse('${ApiEndpoints.baseUrl}${ApiEndpoints.logout}');

        final response = await http.post(
          url,
          headers: {
            'Authorization': 'Bearer $accessToken',
            'Content-Type': 'application/json',
          },
        );

        print('🔐 Logout API response: ${response.statusCode}');

        if (response.statusCode == 200 || response.statusCode == 201) {
          print('✅ Session logged out on backend');
        } else {
          print('⚠️ Backend logout failed but continuing with local logout');
        }
      }
    } catch (e) {
      print('⚠️ Error calling logout API: $e');
      print('⚠️ Continuing with local logout anyway');
    } finally {
      // Always clear local storage regardless of API call result
      await SecureStorageService.clearAll();
      print('✅ Local storage cleared');
    }
  }
}
