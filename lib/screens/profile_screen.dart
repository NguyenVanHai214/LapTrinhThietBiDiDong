import 'package:flutter/material.dart';
import 'package:mini_mart_v2/screens/history_screen.dart';
import 'package:mini_mart_v2/screens/register_screen.dart';
import 'package:mini_mart_v2/widgets/edit_profile_screen.dart';
import 'package:mini_mart_v2/widgets/login_screen.dart';
import 'package:provider/provider.dart';
import '../constants.dart';
import '../providers/user_provider.dart';

class ProfileScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // Lắng nghe dữ liệu từ UserProvider
    final user = Provider.of<UserProvider>(context);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text("Tài khoản", style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: IconThemeData(color: Colors.black),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(height: 20),

            // --- LOGIC HIỂN THỊ HEADER ---
            user.isLoggedIn
                ? _buildLoggedInHeader(context, user) // Đã đăng nhập
                : _buildGuestHeader(context), // Chưa đăng nhập

            SizedBox(height: 30),

            // Menu
            _buildMenuItem(Icons.history, "Lịch sử đơn hàng", () {
              // Kiểm tra nếu chưa đăng nhập thì không cho vào
              if (!user.isLoggedIn) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Vui lòng đăng nhập để xem lịch sử!")),
                );
                return;
              }

              // Chuyển sang màn hình lịch sử
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => OrderHistoryScreen()),
              );
            }),
            _buildMenuItem(Icons.location_on_outlined, "Sổ địa chỉ", () {}),
            _buildMenuItem(Icons.payment, "Phương thức thanh toán", () {}),
            Divider(),

            // Nút Đăng xuất (Chỉ hiện khi đã đăng nhập)
            if (user.isLoggedIn)
              _buildMenuItem(Icons.logout, "Đăng xuất", () {
                // --- SỬA Ở ĐÂY ---
                user.logout(); // 1. Xóa dữ liệu đăng nhập trong Provider

                // 2. Đóng màn hình Profile và trả về 'false'
                // để HomeScreen biết là đã đăng xuất và đổi lại icon rỗng
                Navigator.pop(context, false);
                // ----------------
              }, isRed: true),
          ],
        ),
      ),
    );
  }

  // Header cho khách vãng lai
  // Header cho khách vãng lai (Đã tách thành 2 nút)
  Widget _buildGuestHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 20,
      ), // Thêm padding 2 bên cho đẹp
      child: Column(
        children: [
          CircleAvatar(
            radius: 50,
            backgroundColor: Colors.grey[200],
            child: Icon(Icons.person, size: 50, color: Colors.grey),
          ),
          SizedBox(height: 20),

          // --- HÀNG CHỨA 2 NÚT ---
          Row(
            children: [
              // 1. NÚT ĐĂNG NHẬP (Màu đậm)
              Expanded(
                child: ElevatedButton(
                  onPressed: () async {
                    // Chờ kết quả từ LoginScreen
                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => LoginScreen()),
                    );

                    // Nếu đăng nhập thành công (trả về true)
                    if (result == true) {
                      Navigator.pop(context, true);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kPrimaryColor,
                    padding: EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(
                    "Đăng nhập",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              SizedBox(width: 15), // Khoảng cách giữa 2 nút
              // 2. NÚT ĐĂNG KÝ (Viền màu, nền trắng)
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    // Chuyển sang màn hình Đăng ký
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => RegisterScreen()),
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    side: BorderSide(
                      color: kPrimaryColor,
                      width: 1.5,
                    ), // Viền màu
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(
                    "Đăng ký",
                    style: TextStyle(
                      color: kPrimaryColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Header cho người dùng đã đăng nhập
  Widget _buildLoggedInHeader(BuildContext context, UserProvider user) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => EditProfileScreen()),
      ),
      child: Column(
        children: [
          Stack(
            children: [
              CircleAvatar(
                radius: 50,
                // Dùng ảnh từ Provider
                backgroundImage: AssetImage('assets/images/avatar.jpg'),
                onBackgroundImageError: (_, __) {
                  // Xử lý nếu link ảnh lỗi (tùy chọn)
                },
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  padding: EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: kPrimaryColor,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: Icon(Icons.edit, size: 16, color: Colors.white),
                ),
              ),
            ],
          ),
          SizedBox(height: 10),
          Text(
            user.name,
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          Text(user.phone, style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildMenuItem(
    IconData icon,
    String title,
    VoidCallback onTap, {
    bool isRed = false,
  }) {
    return ListTile(
      leading: Container(
        padding: EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.grey[100],
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: isRed ? Colors.red : kPrimaryColor),
      ),
      title: Text(
        title,
        style: TextStyle(color: isRed ? Colors.red : Colors.black87),
      ),
      trailing: Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
      onTap: onTap,
    );
  }
}
