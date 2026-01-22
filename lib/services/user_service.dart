import '../models/user_model.dart';
import 'api_service.dart';

class UserService {
  final ApiService _apiService = ApiService();

  Future<Map<String, dynamic>> getAllUsers() async {
    return await _apiService.get('/users');
  }



  Future<Map<String, dynamic>> getUserById(int id) async {
    return await _apiService.get('/users/$id');
  }


  Future<Map<String, dynamic>> createUser(Map<String, dynamic> userData) async {
    return await _apiService.post('/users', userData);
  }

  Future<Map<String, dynamic>> updateUser(int id, Map<String, dynamic> userData) async {
    return await _apiService.patch('/users/$id', userData);
  }

  Future<Map<String, dynamic>> deleteUser(int id) async {
    return await _apiService.delete('/users/$id');

  }


  Future<Map<String, dynamic>> updatePassword(int id, String password) async {
    return await _apiService.patch('/users/updatePassword/$id', {
      'Password': password,
    });
  }
}
