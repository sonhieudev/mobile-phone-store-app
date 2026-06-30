import 'package:flutter/material.dart';
import '../services/cart_service.dart';
import '../models/cart.dart';
import '../services/order_service.dart';
import '../services/pocketbase_service.dart';
import '../models/order.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  bool _isLoading = true;
  final pb = PocketBaseService().pb;
  late final OrderService _orderService;

  @override
  void initState() {
    super.initState();
    _orderService = OrderService(pb);
    _loadCart();
  }

  Future<void> _loadCart() async {
    setState(() => _isLoading = true);
    await CartService.loadCart();
    setState(() => _isLoading = false);
  }

  Future<void> _incrementQuantity(CartItem item) async {
    final newQuantity = item.quantity + 1;
    await CartService.updateQuantity(item.id, newQuantity);
    await _loadCart();
  }

  Future<void> _decrementQuantity(CartItem item) async {
    if (item.quantity > 1) {
      final newQuantity = item.quantity - 1;
      await CartService.updateQuantity(item.id, newQuantity);
      await _loadCart();
    }
  }

  Future<void> _removeItem(CartItem item) async {
    final db = await CartService.database;

    print('Xóa item id: ${item.id}');

    final deletedCount = await db.delete(
      'cart_items',
      where: 'id = ?',
      whereArgs: [item.id],
    );

    print('Deleted rows: $deletedCount');

    CartService.items.removeWhere((i) => i.id == item.id);

    await CartService.loadCart();

    if (mounted) setState(() {});
  }

  Future<void> _checkout() async {
    final items = CartService.items;
    if (items.isEmpty) return;

    try {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Đang xử lý thanh toán...')));

      final user = pb.authStore.model;
      if (user == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Bạn chưa đăng nhập!'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }
      final userId = user.id;

      for (var item in items) {
        final order = Order(
          id: '',
          name: item.name,
          imageUrl: item.imageUrl,
          price: item.price,
          quantity: item.quantity,
          selectedSize: item.selectedSize,
          selectedColor: item.selectedColor,
          userId: userId,
        );
        await _orderService.createOrder(order);
      }

      await CartService.clearCart();

      if (mounted) {
        setState(() {});
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Thanh toán thành công 🎉')),
        );
      }
    } catch (e, stackTrace) {
      print('❌ Lỗi khi thanh toán: $e');
      print('📜 StackTrace: $stackTrace');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Lỗi khi thanh toán: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = CartService.items;
    final total = items.fold(
      0.0,
      (sum, item) => sum + item.price * item.quantity,
    );

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FB),
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 150, 205, 249),
        title: Row(
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 8.0),
              child: Image.asset('assets/logo.png', height: 32),
            ),
            const SizedBox(width: 8),
            const Text(
              'Giỏ hàng',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.list_alt),
            onPressed: () {
              Navigator.pushNamed(context, '/orders');
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            children: [
              Expanded(
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : items.isEmpty
                    ? const Center(child: Text('Giỏ hàng trống'))
                    : ListView.builder(
                        itemCount: items.length,
                        itemBuilder: (context, index) {
                          final item = items[index];
                          return Card(
                            margin: const EdgeInsets.symmetric(vertical: 6),
                            child: ListTile(
                              leading: Image.network(
                                item.imageUrl,
                                width: 70,
                                height: 70,
                                fit: BoxFit.cover,
                              ),
                              title: Text(item.name),
                              subtitle: Text(
                                '${item.selectedSize} • ${item.selectedColor}\n${item.price.toStringAsFixed(0)}đ',
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    onPressed: () => _decrementQuantity(item),
                                    icon: const Icon(Icons.remove_circle),
                                  ),
                                  Text('${item.quantity}'),
                                  IconButton(
                                    onPressed: () => _incrementQuantity(item),
                                    icon: const Icon(Icons.add_circle),
                                  ),
                                  IconButton(
                                    onPressed: () => _removeItem(item),
                                    icon: const Icon(
                                      Icons.delete,
                                      color: Colors.red,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 4,
                      offset: Offset(0, -2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Tổng cộng'),
                          Text(
                            '${total.toStringAsFixed(0)}đ',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),

                    ElevatedButton(
                      onPressed: items.isEmpty
                          ? null
                          : () {
                              showDialog(
                                context: context,
                                builder: (context) {
                                  return AlertDialog(
                                    title: const Text("Xác nhận thanh toán"),
                                    content: const Text(
                                      "Bạn có chắc chắn muốn đặt hàng không?",
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.pop(context),
                                        child: const Text("Hủy"),
                                      ),
                                      TextButton(
                                        onPressed: () {
                                          Navigator.pop(context);
                                          _checkout();
                                        },
                                        child: const Text("Đồng ý"),
                                      ),
                                    ],
                                  );
                                },
                              );
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.amber[700],
                        padding: const EdgeInsets.symmetric(
                          vertical: 14,
                          horizontal: 24,
                        ),
                      ),
                      child: const Text(
                        'Thanh toán',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
