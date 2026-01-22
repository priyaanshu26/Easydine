class OrderModel {
  final int? orderId;
  final int tableId;
  final double? totalAmount;
  final String orderStatus;
  final int restaurantId;
  final String? createdAt;

  OrderModel({
    this.orderId,
    required this.tableId,
    this.totalAmount,
    required this.orderStatus,
    required this.restaurantId,
    this.createdAt,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      orderId: json['OrderID'] is String ? int.tryParse(json['OrderID']) : json['OrderID'],
      tableId: json['TableID'] is String ? int.tryParse(json['TableID']) ?? 0 : json['TableID'] ?? 0,
      totalAmount: _parseDouble(json['TotalAmount']),
      orderStatus: json['OrderStatus']?.toString() ?? 'pending',
      restaurantId: json['RestaurantID'] is String ? int.tryParse(json['RestaurantID']) ?? 0 : json['RestaurantID'] ?? 0,
      createdAt: json['CreatedAt']?.toString(),
    );
  }

  static double? _parseDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  Map<String, dynamic> toJson() {
    return {
      if (orderId != null) 'OrderID': orderId,
      'TableID': tableId,
      if (totalAmount != null) 'TotalAmount': totalAmount,
      'OrderStatus': orderStatus,
      'RestaurantID': restaurantId,
    };
  }
}
