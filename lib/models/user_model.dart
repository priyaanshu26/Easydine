class UserModel {
  final int userId;
  final String userName;
  final String userRole;
  final int restaurantId;

  UserModel({
    required this.userId,
    required this.userName,
    required this.userRole,
    required this.restaurantId,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      userId: json['UserID'] is String ? int.tryParse(json['UserID']) ?? 0 : json['UserID'] ?? 0,
      userName: json['UserName']?.toString() ?? '',
      userRole: json['UserRole']?.toString() ?? '',
      restaurantId: json['RestaurantID'] is String ? int.tryParse(json['RestaurantID']) ?? 0 : json['RestaurantID'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'UserID': userId,
      'UserName': userName,
      'UserRole': userRole,
      'RestaurantID': restaurantId,
    };
  }
}
