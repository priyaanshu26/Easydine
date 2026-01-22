class MenuItemModel {
  final int? itemId;
  final String itemName;
  final double itemPrice;
  final int categoryId;
  final String? itemImagePath;
  final int restaurantId;

  MenuItemModel({
    this.itemId,
    required this.itemName,
    required this.itemPrice,
    required this.categoryId,
    this.itemImagePath,
    required this.restaurantId,
  });

  factory MenuItemModel.fromJson(Map<String, dynamic> json) {
    return MenuItemModel(
      itemId: json['MenuItemID'] is String ? int.tryParse(json['MenuItemID']) : json['MenuItemID'],
      itemName: json['MenuItemName']?.toString() ?? '',
      itemPrice: _parsePrice(json['MenuItemPrice']),
      categoryId: json['MenuCategoryID'] is String ? int.tryParse(json['MenuCategoryID']) ?? 0 : json['MenuCategoryID'] ?? 0,
      itemImagePath: json['MenuItemImagePath']?.toString(),
      restaurantId: json['RestaurantID'] is String ? int.tryParse(json['RestaurantID']) ?? 0 : json['RestaurantID'] ?? 0,
    );
  }

  static double _parsePrice(dynamic price) {
    if (price == null) return 0.0;
    if (price is double) return price;
    if (price is int) return price.toDouble();
    if (price is String) return double.tryParse(price) ?? 0.0;
    return 0.0;
  }

  Map<String, dynamic> toJson() {
    return {
      if (itemId != null) 'MenuItemID': itemId,
      'MenuItemName': itemName,
      'MenuItemPrice': itemPrice,
      'MenuCategoryID': categoryId,
      if (itemImagePath != null) 'MenuItemImagePath': itemImagePath,
      'RestaurantID': restaurantId,
    };
  }
}
