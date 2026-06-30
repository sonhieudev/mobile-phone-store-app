import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class ThongTinCaNhanPage extends StatefulWidget {
  const ThongTinCaNhanPage({super.key});

  @override
  State<ThongTinCaNhanPage> createState() => _ThongTinCaNhanPageState();
}

class _ThongTinCaNhanPageState extends State<ThongTinCaNhanPage> {
  String hoTen = '';
  String email = '';
  String soDienThoai = '';
  String diaChi = '';
  bool isLoading = true;

  final _auth = AuthService();

  @override
  void initState() {
    super.initState();
    _loadUserInfo();
  }

  Future<void> _loadUserInfo() async {
    if (!_auth.isLoggedIn) {
      setState(() => isLoading = false);
      return;
    }

    final user = _auth.pb.authStore.model;
    if (user == null) {
      setState(() => isLoading = false);
      return;
    }

    try {
      final profile = await _auth.pb.collection('users').getOne(user.id);
      setState(() {
        hoTen = profile.data['User_name'] ?? '';
        email = profile.data['email'] ?? '';
        soDienThoai = profile.data['phone'] ?? '';
        diaChi = profile.data['address'] ?? '';
        isLoading = false;
      });
    } catch (e) {
      print("Lỗi load user info: $e");
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F6FC),
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF9ED0FA), Color(0xFFB4E0FF)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        title: const Text(
          'Thông tin cá nhân',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.black,
            letterSpacing: 0.5,
          ),
        ),
        centerTitle: true,
        elevation: 2,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 20,
                ),
                child: Column(
                  children: [
                    _buildInfoCard('Họ tên', hoTen),
                    _buildInfoCard('Email', email),
                    _buildInfoCard('Số điện thoại', soDienThoai),
                    _buildInfoCard('Địa chỉ', diaChi),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF9ED0FA),
                        padding: const EdgeInsets.symmetric(
                          vertical: 14,
                          horizontal: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25),
                        ),
                      ),
                      onPressed: () => _showEditInfoDialog(context),
                      child: const Text(
                        'Sửa thông tin',
                        style: TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF9ED0FA),
                        padding: const EdgeInsets.symmetric(
                          vertical: 14,
                          horizontal: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25),
                        ),
                      ),
                      onPressed: () => _showChangePasswordDialog(context),
                      child: const Text(
                        'Đổi mật khẩu',
                        style: TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildInfoCard(String title, String value) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.symmetric(vertical: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ListTile(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(value, style: const TextStyle(color: Colors.black54)),
      ),
    );
  }

  void _showEditInfoDialog(BuildContext context) {
    final nameController = TextEditingController(text: hoTen);
    final phoneController = TextEditingController(text: soDienThoai);
    final addressController = TextEditingController(text: diaChi);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Text('Sửa thông tin'),
        content: SingleChildScrollView(
          child: Column(
            children: [
              _buildTextField(nameController, 'Họ tên'),
              _buildTextField(phoneController, 'Số điện thoại'),
              _buildTextField(addressController, 'Địa chỉ'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy', style: TextStyle(color: Colors.redAccent)),
          ),
          ElevatedButton(
            onPressed: () async {
              final userId = _auth.pb.authStore.model?.id;
              if (userId == null) return;

              try {
                await _auth.pb
                    .collection('users')
                    .update(
                      userId,
                      body: {
                        'User_name': nameController.text,
                        'phone': phoneController.text,
                        'address': addressController.text,
                      },
                    );

                final updatedProfile = await _auth.pb
                    .collection('users')
                    .getOne(userId);

                setState(() {
                  hoTen = updatedProfile.data['User_name'] ?? '';
                  soDienThoai = updatedProfile.data['phone'] ?? '';
                  diaChi = updatedProfile.data['address'] ?? '';
                });

                Navigator.pop(context);
              } catch (e) {
                print("Lỗi cập nhật info: $e");
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Cập nhật thất bại')),
                );
              }
            },
            child: const Text('Lưu', style: TextStyle(color: Colors.black)),
          ),
        ],
      ),
    );
  }

  void _showChangePasswordDialog(BuildContext context) {
    final oldController = TextEditingController();
    final newController = TextEditingController();
    final confirmController = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Text('Đổi mật khẩu'),
        content: SingleChildScrollView(
          child: Column(
            children: [
              _buildTextField(oldController, 'Mật khẩu cũ', obscure: true),
              _buildTextField(newController, 'Mật khẩu mới', obscure: true),
              _buildTextField(
                confirmController,
                'Xác nhận mật khẩu',
                obscure: true,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy', style: TextStyle(color: Colors.redAccent)),
          ),
          ElevatedButton(
            onPressed: () async {
              final oldPass = oldController.text;
              final newPass = newController.text;
              final confirm = confirmController.text;

              if (oldPass.isEmpty || newPass.isEmpty || newPass != confirm) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Điền đầy đủ và mật khẩu mới phải khớp'),
                  ),
                );
                return;
              }

              final userId = _auth.pb.authStore.model?.id;
              if (userId == null) return;

              try {
                await _auth.pb
                    .collection('users')
                    .update(
                      userId,
                      body: {
                        'oldPassword': oldPass,
                        'password': newPass,
                        'passwordConfirm': confirm,
                      },
                    );

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Đổi mật khẩu thành công')),
                );
                Navigator.pop(context);
              } catch (e) {
                print("Lỗi đổi mật khẩu: $e");
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Đổi mật khẩu thất bại: $e')),
                );
              }
            },
            child: const Text('Lưu', style: TextStyle(color: Colors.black)),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController c,
    String label, {
    bool obscure = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextField(
        controller: c,
        obscureText: obscure,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: const Color(0xFFF8FBFF),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }
}
