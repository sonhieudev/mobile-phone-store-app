import 'package:pocketbase/pocketbase.dart';

class Order {
  final String id;
  final String name;
  final String imageUrl;
  final double price;
  final int quantity;
  final String selectedSize;
  final String selectedColor;
  final String userId;
  final String? status;

  Order({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.price,
    required this.quantity,
    required this.selectedSize,
    required this.selectedColor,
    required this.userId,
    this.status,
  });

  factory Order.fromRecord(RecordModel record) {
    return Order(
      id: record.id,
      name: record.getStringValue('name'),
      imageUrl: record.getStringValue('image_url'),
      price: record.getDoubleValue('price'),
      quantity: record.getIntValue('quantity'),
      selectedSize: record.getStringValue('selected_size'),
      selectedColor: record.getStringValue('selected_color'),
      userId: record.getStringValue('user_id'),
      status: record.getStringValue('status'),
    );
  }
}
