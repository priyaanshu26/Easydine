import '../models/order_model.dart';
import '../models/order_item_model.dart';
import 'api_service.dart';


//Order
class OrderService {
  final ApiService _apiService = ApiService();

  Future<Map<String, dynamic>> getAllOrders() async {
    return await _apiService.get('/orders');
  }

  Future<Map<String, dynamic>> getOrderById(int id) async {
    return await _apiService.get('/orders/$id');
  }

  Future<Map<String, dynamic>> createOrder(OrderModel order) async {
    return await _apiService.post('/orders', order.toJson());
  }

  Future<Map<String, dynamic>> updateOrder(int id, OrderModel order) async {
    return await _apiService.patch('/orders/$id', order.toJson());
  }

  Future<Map<String, dynamic>> deleteOrder(int id) async {
    return await _apiService.delete('/orders/$id');
  }



  // Order item
  Future<Map<String, dynamic>> getOrderItems(int orderId) async {
    return await _apiService.get('/order-items/order/$orderId');
  }

  Future<Map<String, dynamic>> addOrderItem(OrderItemModel item) async {
    return await _apiService.post('/order-items', item.toJson());
  }

  Future<Map<String, dynamic>> updateOrderItem(int id, OrderItemModel item) async {
    return await _apiService.patch('/order-items/$id', item.toJson());
  }

  Future<Map<String, dynamic>> deleteOrderItem(int id) async {
    return await _apiService.delete('/order-items/$id');
  }
}
