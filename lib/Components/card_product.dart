import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import '../models/smart_phone.dart';
import '../ui/chi_tiet_san_pham.dart';
import '../models/cart.dart';
import '../services/cart_service.dart';

class CardProduct extends StatefulWidget {
  final Smart_phone product;
  const CardProduct({super.key, required this.product});

  @override
  State<CardProduct> createState() => _CardProductState();
}

class _CardProductState extends State<CardProduct> {
  int _currentImage = 0;
  double _parsePrice(String priceString) {
    final digitsOnly = priceString.replaceAll(RegExp(r'[^0-9]'), '');
    return double.tryParse(digitsOnly) ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ChiTietSanPhamPage(product: product),
                  ),
                );
              },
              child: CarouselSlider(
                items: [product.image_Url, ...product.imageList].map((imgUrl) {
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.network(imgUrl, fit: BoxFit.cover),
                  );
                }).toList(),
                options: CarouselOptions(
                  autoPlay: true,
                  viewportFraction: 1.0,
                  onPageChanged: (i, _) => setState(() => _currentImage = i),
                ),
              ),
            ),
          ),

          const SizedBox(height: 8),

          Text(
            product.name,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          ),

          const SizedBox(height: 4),

          Text(
            product.price,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.redAccent,
            ),
          ),

          const SizedBox(height: 6),

          SizedBox(
            height: 34,
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                _showConfirmDialog(context, product);
              },
              icon: const Icon(Icons.shopping_cart_outlined, size: 18),
              label: const Text("Thêm giỏ hàng"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.amber[700],
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showConfirmDialog(BuildContext context, Smart_phone product) {
    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text("Xác nhận"),
          content: Text("Bạn muốn thêm '${product.name}' vào giỏ hàng?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Không"),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(context);

                final newItem = CartItem(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  name: product.name,
                  imageUrl: product.image_Url,
                  price: _parsePrice(product.price),
                  quantity: 1,
                  selectedSize: "128GB",
                  selectedColor: "Xanh",
                );

                // Lưu vào SQLite
                await CartService.addToCart(newItem);

                // Load lại cache
                await CartService.loadCart();

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${product.name} đã thêm vào giỏ hàng'),
                    duration: const Duration(seconds: 1),
                    backgroundColor: Colors.green,
                  ),
                );
              },
              child: const Text("Có"),
            ),
          ],
        );
      },
    );
  }
}
