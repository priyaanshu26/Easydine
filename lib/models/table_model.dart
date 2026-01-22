class TableModel {
  final int? tableId;
  final String tableNumber;
  final int? tableCapacity;
  final String tableStatus;
  final int restaurantId;

  TableModel({
    this.tableId,
    required this.tableNumber,
    this.tableCapacity,
    required this.tableStatus,
    required this.restaurantId,
  });

  factory TableModel.fromJson(Map<String, dynamic> json) {
    return TableModel(
      tableId: json['TableID'] is String ? int.tryParse(json['TableID']) : json['TableID'],
      tableNumber: json['TableNumber']?.toString() ?? '',
      tableCapacity: json['TableCapacity'] is String ? int.tryParse(json['TableCapacity']) : json['TableCapacity'],
      tableStatus: json['TableStatus']?.toString() ?? 'free',
      restaurantId: json['RestaurantID'] is String ? int.tryParse(json['RestaurantID']) ?? 0 : json['RestaurantID'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (tableId != null) 'TableID': tableId,
      'TableNumber': tableNumber,
      if (tableCapacity != null) 'TableCapacity': tableCapacity,
      'TableStatus': tableStatus,
      'RestaurantID': restaurantId,
    };
  }
}
