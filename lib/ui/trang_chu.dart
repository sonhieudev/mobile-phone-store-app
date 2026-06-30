import 'package:flutter/material.dart';
import '../models/smart_phone.dart';
import '../Components/card_product.dart';
import '../services/smartphone_service.dart';
import 'package:pocketbase/pocketbase.dart';
import 'Dang_nhap.dart';
import 'thong_tin_ca_nhan.dart';
import 'cart_screen.dart';
import 'orders_screen.dart';
import '../services/auth_service.dart';

class TrangChuPage extends StatefulWidget {
  const TrangChuPage({super.key});

  @override
  State<TrangChuPage> createState() => _TrangChuPageState();
}

class _TrangChuPageState extends State<TrangChuPage> {
  final TextEditingController _searchController = TextEditingController();
  List<Smart_phone> filteredProducts = [];
  List<Smart_phone> allProducts = [];
  late final SmartPhoneService _smartphoneService;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    final pb = PocketBase('http://10.0.2.2:8090');
    _smartphoneService = SmartPhoneService(pb);
    _loadSmartphones();
  }

  Future<void> _loadSmartphones() async {
    setState(() {
      isLoading = true;
    });

    try {
      final smartphones = await _smartphoneService.getAllSmartphones();
      setState(() {
        allProducts = smartphones;
        filteredProducts = smartphones;
        isLoading = false;
      });
    } catch (e) {
      print('Lỗi khi tải danh sách điện thoại: $e');
      setState(() {
        allProducts = Smart_phone.samples;
        filteredProducts = Smart_phone.samples;
        isLoading = false;
      });
    }
  }

  void _filterProducts(String query) {
    if (query.isEmpty) {
      setState(() {
        filteredProducts = allProducts;
      });
    } else {
      setState(() {
        filteredProducts = allProducts
            .where(
              (product) =>
                  product.name.toLowerCase().contains(query.toLowerCase()) ||
                  product.company.toLowerCase().contains(query.toLowerCase()),
            )
            .toList();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FB),
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 150, 205, 249),
        titleSpacing: 0,
        title: Row(
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 8.0),
              child: Image.asset('assets/logo.png', height: 32),
            ),
            const SizedBox(width: 8),
            const Text(
              "Anh7shop",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.shopping_cart_outlined),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const CartScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.receipt_long_outlined),
            tooltip: "Đơn hàng của tôi",
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const OrdersScreen()),
              );
            },
          ),
          // 🔽 Nút đăng xuất có xác nhận
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: "Đăng xuất",
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Xác nhận đăng xuất'),
                  content: const Text('Bạn có chắc chắn muốn đăng xuất không?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: const Text('Không'),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.redAccent,
                      ),
                      onPressed: () => Navigator.pop(ctx, true),
                      child: const Text('Có'),
                    ),
                  ],
                ),
              );

              if (confirm == true) {
                final auth = AuthService();
                await auth.logout();

                // Chuyển về màn hình đăng nhập
                if (context.mounted) {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginPage()),
                    (route) => false,
                  );
                }
              }
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.only(bottom: bottomInset),
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (v) {
                      _filterProducts(v);
                      setState(() {});
                    },
                    decoration: InputDecoration(
                      hintText: 'Tìm kiếm điện thoại...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchController.clear();
                                _filterProducts('');
                                setState(() {});
                              },
                            )
                          : null,
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 10,
                        horizontal: 15,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(25),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 150,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _buildBanner('assets/Banner1.jpg'),
                      _buildBanner('assets/Banner2.jpg'),
                      _buildBanner('assets/Banner3.jpg'),
                      _buildBanner('assets/Banner1.jpg'),
                      _buildBanner('assets/Banner2.jpg'),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color.fromARGB(255, 150, 205, 249),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const ThongTinCaNhanPage(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.account_circle, color: Colors.black),
                    label: const Text(
                      'Xem thông tin cá nhân',
                      style: TextStyle(fontSize: 16, color: Colors.black),
                    ),
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 10)),
              isLoading
                  ? const SliverToBoxAdapter(
                      child: Center(
                        child: Padding(
                          padding: EdgeInsets.all(20),
                          child: CircularProgressIndicator(),
                        ),
                      ),
                    )
                  : filteredProducts.isEmpty
                  ? const SliverToBoxAdapter(
                      child: Center(
                        child: Padding(
                          padding: EdgeInsets.all(20),
                          child: Text(
                            'Không tìm thấy sản phẩm nào',
                            style: TextStyle(fontSize: 16, color: Colors.grey),
                          ),
                        ),
                      ),
                    )
                  : SliverPadding(
                      padding: const EdgeInsets.all(8),
                      sliver: SliverGrid(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 8,
                              mainAxisSpacing: 8,
                              childAspectRatio: 0.45,
                            ),
                        delegate: SliverChildBuilderDelegate((context, index) {
                          return CardProduct(product: filteredProducts[index]);
                        }, childCount: filteredProducts.length),
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBanner(String imagePath) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 5),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(15),
        child: Image.asset(imagePath, width: 300, fit: BoxFit.cover),
      ),
    );
  }
}
