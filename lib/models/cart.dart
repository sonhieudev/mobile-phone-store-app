class CartItem {
  final String id;
  final String name;
  final String imageUrl;
  final double price;
  int quantity;
  final String selectedSize;
  final String selectedColor;

  CartItem({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.price,
    this.quantity = 1,
    required this.selectedSize,
    required this.selectedColor,
  });
}
