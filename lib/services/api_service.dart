import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const String baseUrl = 'https://resback.sampaarsh.cloud';

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  Future<Map<String, String>> getHeaders() async {
    final token = await getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Future<Map<String, dynamic>> get(String endpoint) async {
    try {
      final response = await http.get(
        Uri.parse(baseUrl + endpoint),
        headers: await getHeaders(),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {
        'error': true,
        'message': 'error',
      };
    }
  }

  Future<Map<String, dynamic>> post(String endpoint,
      Map<String, dynamic> body) async {
    try {
      final response = await http.post(
        Uri.parse(baseUrl + endpoint),
        headers: await getHeaders(),
        body: jsonEncode(body),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {
        'error': true,
        'message': 'error',
      };
    }
  }

  Future<Map<String, dynamic>> patch(String endpoint,
      Map<String, dynamic> body) async {
    try {
      final response = await http.patch(
        Uri.parse(baseUrl + endpoint),
        headers: await getHeaders(),
        body: jsonEncode(body),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {
        'error': true,
        'message': 'error',
      };
    }
  }

  Future<Map<String, dynamic>> delete(String endpoint) async {
    try {
      final response = await http.delete(
        Uri.parse(baseUrl + endpoint),
        headers: await getHeaders(),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {
        'error': true,
        'message': 'error',
      };
    }
  }
}