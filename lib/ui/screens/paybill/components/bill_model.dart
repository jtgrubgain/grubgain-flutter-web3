class Bill {
  final String id;
  final String tableName;
  final double totalAmount;
  final List<OrderItem> items;
  final DateTime dateTime;
  final String? restaurantImage;
  final String restaurantName;
  final String? restaurantLocation;
  final String paymentStatus;

  Bill({
    required this.id,
    required this.tableName,
    required this.totalAmount,
    required this.items,
    required this.dateTime,
    required this.restaurantName,
    this.restaurantImage,
    this.restaurantLocation,
    required this.paymentStatus,
  });
}

class OrderItem {
  final String name;
  final String category;
  final bool isVeg;
  final int quantity;
  final double price;
  final String imageUrl;

  OrderItem({required this.name, required this.category, required this.isVeg, required this.quantity, required this.price, required this.imageUrl});
}
