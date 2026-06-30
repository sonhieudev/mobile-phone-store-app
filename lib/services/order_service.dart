import 'package:pocketbase/pocketbase.dart';
import '../models/order.dart';

class OrderService {
  final PocketBase pb;
  static const String collectionName = 'orders';

  OrderService(this.pb);

  /// Tạo mới 1 đơn hàng
  Future<RecordModel> createOrder(Order order) async {
    if (!pb.authStore.isValid) {
      throw Exception("Bạn chưa đăng nhập");
    }

    final body = {
      "user_id": pb.authStore.model!.id,
      "name": order.name,
      "price": order.price,
      "quantity": order.quantity,
      "selected_size": order.selectedSize,
      "selected_color": order.selectedColor,
      "image_url": order.imageUrl,
      "status": "pending",
    };

    return await pb.collection(collectionName).create(body: body);
  }
Future<List<Order>> getOrdersByUser() async {
    if (!pb.authStore.isValid) {
      throw Exception("Bạn chưa đăng nhập");
    }

    final userId = pb.authStore.model!.id;

    final records = await pb
        .collection(collectionName)
        .getFullList(filter: 'user_id="$userId"', sort: '-created');
    return records.map((r) => Order.fromRecord(r)).toList();
  }


}
