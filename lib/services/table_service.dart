import '../models/table_model.dart';
import 'api_service.dart';



//Table
class TableService {
  final ApiService _apiService = ApiService();

  Future<Map<String, dynamic>> getAllTables() async {
    return await _apiService.get('/tables');
  }

  Future<Map<String, dynamic>> createTable(TableModel table) async {
    return await _apiService.post('/tables', table.toJson());
  }

  Future<Map<String, dynamic>> updateTable(int id, TableModel table) async {
    return await _apiService.patch('/tables/$id', table.toJson());
  }

  Future<Map<String, dynamic>> deleteTable(int id) async {
    return await _apiService.delete('/tables/$id');
  }
}
