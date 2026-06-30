// import 'package:pocketbase/pocketbase.dart';
// import '../models/cart.dart';
// import '../services/cart_service.dart';

// class CheckoutService {
//   final PocketBase pb;
//   CheckoutService(this.pb);

//   Future<void> checkout({
//     required String userId,
//     required String address,
//     required String phone,
//     required String paymentMethod,
//   }) async {
//     // 1️⃣ Lấy dữ liệu giỏ hàng từ SQLite
//     final cartItems = await CartService.getAllItems();

//     if (cartItems.isEmpty) {
//       throw Exception('Giỏ hàng trống, không thể thanh toán.');
//     }

//     // 2️⃣ Tạo đơn hàng trên PocketBase
//     final order = await pb
//         .collection('orders')
//         .create(
//           body: {
//             'user_id': userId,
//             'address': address,
//             'phone': phone,
//             'payment_method': paymentMethod,
//             'status': 'Đang xử lý',
//           },
//         );

//     // 3️⃣ Đẩy từng sản phẩm lên bảng order_items
//     for (final item in cartItems) {
//       await pb
//           .collection('order_items')
//           .create(
//             body: {
//               'order_id': order.id,
//               'shoe_id': item.shoeId.toString(),
//               'quantity': item.quantity,
//               'price': item.price,
//               'size': item.selectedSize,
//               'color': item.selectedColor,
//             },
//           );
//     }

//     // 4️⃣ Xóa giỏ hàng cục bộ sau khi thanh toán thành công
//     await CartService.clearCart();
//   }
// }
