import 'package:shared_preferences/shared_preferences.dart';
import 'api_service.dart';

class AuthService {
  final ApiService _apiService = ApiService();

  Future<Map<String, dynamic>> login(String username, String password) async {
    final response = await _apiService.post('/users/login', {
      'UserName': username,
      'Password': password,
    });

    if (response['error'] == false && response['data'] != null) {

      final token = response['data']['token'];
      await saveToken(token);
    }

    return response;
  }

  Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
  }

  Future<bool> isLogin() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;

  }
}
