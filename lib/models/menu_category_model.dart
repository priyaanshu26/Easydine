class MenuCategoryModel {
  final int? categoryId;
  final String categoryName;
  final String? categoryImagePath;
  final int restaurantId;

  MenuCategoryModel({
    this.categoryId,
    required this.categoryName,
    this.categoryImagePath,
    required this.restaurantId,
  });

  factory MenuCategoryModel.fromJson(Map<String, dynamic> json) {
    return MenuCategoryModel(
      categoryId: json['MenuCategoryID'] is String ? int.tryParse(json['MenuCategoryID']) : json['MenuCategoryID'],
      categoryName: json['MenuCategoryName']?.toString() ?? '',
      categoryImagePath: json['MenuCategoryImagePath']?.toString(),
      restaurantId: json['RestaurantID'] is String ? int.tryParse(json['RestaurantID']) ?? 0 : json['RestaurantID'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (categoryId != null) 'MenuCategoryID': categoryId,
      'MenuCategoryName': categoryName,
      if (categoryImagePath != null) 'MenuCategoryImagePath': categoryImagePath,
      'RestaurantID': restaurantId,
    };
  }
}
