class OrderItemModel {
  final int? orderItemId;
  final int orderId;
  final int menuItemId;
  final int quantity;
  final double? subTotal;
  final String? menuItemName;
  final double? menuItemPrice;

  OrderItemModel({
    this.orderItemId,
    required this.orderId,
    required this.menuItemId,
    required this.quantity,
    this.subTotal,
    this.menuItemName,
    this.menuItemPrice,
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    return OrderItemModel(
      orderItemId: json['OrderItemID'] is String ? int.tryParse(json['OrderItemID']) : json['OrderItemID'],
      orderId: json['OrderID'] is String ? int.tryParse(json['OrderID']) ?? 0 : json['OrderID'] ?? 0,
      menuItemId: json['MenuItemID'] is String ? int.tryParse(json['MenuItemID']) ?? 0 : json['MenuItemID'] ?? 0,
      quantity: json['Quantity'] is String ? int.tryParse(json['Quantity']) ?? 1 : json['Quantity'] ?? 1,
      subTotal: _parseDouble(json['SubTotal']),
      menuItemName: json['MenuItemName']?.toString(),
      menuItemPrice: _parseDouble(json['MenuItemPrice']),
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
      if (orderItemId != null) 'OrderItemID': orderItemId,
      'OrderID': orderId,
      'MenuItemID': menuItemId,
      'Quantity': quantity,
    };
  }
}
