import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/cart.dart';

class CartService {
  static Database? _database;
  static final List<CartItem> _cartItems = [];

  static List<CartItem> get items => _cartItems;

  static Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await openDatabase(
      join(await getDatabasesPath(), 'cart.db'),
      onCreate: (db, version) {
        return db.execute('''CREATE TABLE cart_items(
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            imageUrl TEXT NOT NULL,
            price REAL NOT NULL,
            quantity INTEGER NOT NULL,
            selectedSize TEXT NOT NULL,
            selectedColor TEXT NOT NULL,
            userId TEXT NOT NULL
          )''');
      },
      version: 1,
    );

    return _database!;
  }

  static Future<void> addToCart(
    CartItem item, {
    String userId = 'default',
  }) async {
    final db = await database;

    final List<Map<String, dynamic>> existing = await db.query(
      'cart_items',
      where:
          'name = ? AND selectedSize = ? AND selectedColor = ? AND userId = ?',
      whereArgs: [item.name, item.selectedSize, item.selectedColor, userId],
    );

    if (existing.isEmpty) {
      await db.insert('cart_items', {
        'id': item.id,
        'name': item.name,
        'imageUrl': item.imageUrl,
        'price': item.price,
        'quantity': item.quantity,
        'selectedSize': item.selectedSize,
        'selectedColor': item.selectedColor,
        'userId': userId,
      });

      _cartItems.add(item);
    } else {
      final existingItem = existing.first;
      final newQuantity = (existingItem['quantity'] as int) + item.quantity;

      await db.update(
        'cart_items',
        {'quantity': newQuantity},
        where: 'id = ?',
        whereArgs: [existingItem['id']],
      );

      final index = _cartItems.indexWhere((i) => i.id == existingItem['id']);
      if (index != -1) {
        _cartItems[index].quantity = newQuantity;
      }
    }
  }

  static Future<void> loadCart({String userId = 'default'}) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'cart_items',
      where: 'userId = ?',
      whereArgs: [userId],
    );

    _cartItems.clear();
    _cartItems.addAll(
      maps.map((item) {
        // SQLite may return numeric values as int or double -> cast via num then convert
        final priceNum = item['price'] as num;
        final quantityNum = item['quantity'] as num;

        return CartItem(
          id: item['id'] as String,
          name: item['name'] as String,
          imageUrl: item['imageUrl'] as String,
          price: priceNum.toDouble(),
          quantity: quantityNum.toInt(),
          selectedSize: item['selectedSize'] as String,
          selectedColor: item['selectedColor'] as String,
        );
      }).toList(),
    );
  }

  static Future<void> removeFromCart(String id) async {
    final db = await database;
    await db.delete('cart_items', where: 'id = ?', whereArgs: [id]);

    _cartItems.removeWhere((item) => item.id == id);
  }

  // Cập nhật số lượng sản phẩm theo id
  static Future<void> updateQuantity(String id, int quantity) async {
    final db = await database;
    await db.update(
      'cart_items',
      {'quantity': quantity},
      where: 'id = ?',
      whereArgs: [id],
    );

    final index = _cartItems.indexWhere((i) => i.id == id);
    if (index != -1) {
      _cartItems[index].quantity = quantity;
    }
  }

  static Future<void> clearCart({String userId = 'default'}) async {
    final db = await database;
    await db.delete('cart_items', where: 'userId = ?', whereArgs: [userId]);

    _cartItems.clear();
  }
}
