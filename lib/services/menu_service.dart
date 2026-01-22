import '../models/menu_category_model.dart';
import '../models/menu_item_model.dart';
import 'api_service.dart';

class MenuService {
  final ApiService _apiService = ApiService();


  //Categry
  Future<Map<String, dynamic>> getAllCategories() async {
    return await _apiService.get('/menu-categories');
  }

  Future<Map<String, dynamic>> createCategory(MenuCategoryModel category) async {
    return await _apiService.post('/menu-categories', category.toJson());
  }

  Future<Map<String, dynamic>> updateCategory(int id, MenuCategoryModel category) async {
    return await _apiService.patch('/menu-categories/$id', category.toJson());
  }

  Future<Map<String, dynamic>> deleteCategory(int id) async {
    return await _apiService.delete('/menu-categories/$id');
  }




//Menu
  Future<Map<String, dynamic>> getAllMenuItems() async {
    return await _apiService.get('/menu-items');
  }

  Future<Map<String, dynamic>> getItemsByCategory(int categoryId) async {
    return await _apiService.get('/menu-items/category/$categoryId');
  }

  Future<Map<String, dynamic>> createMenuItem(MenuItemModel item) async {
    return await _apiService.post('/menu-items', item.toJson());
  }

  Future<Map<String, dynamic>> updateMenuItem(int id, MenuItemModel item) async {
    return await _apiService.patch('/menu-items/$id', item.toJson());
  }

  Future<Map<String, dynamic>> deleteMenuItem(int id) async {
    return await _apiService.delete('/menu-items/$id');
  }
}
