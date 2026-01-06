import 'package:flutter/material.dart';
import '../constants.dart'; // Đảm bảo bạn import file chứa kPrimaryColor
import 'package:mini_mart_v2/widgets/login_screen.dart';

class RegisterScreen extends StatefulWidget {
  @override
  _RegisterScreenState createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  // Quản lý dữ liệu nhập vào
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  // Key để kiểm tra form (validation)
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 20),
              Text(
                "Đăng ký tài khoản",
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: kPrimaryColor,
                ),
              ),
              SizedBox(height: 10),
              Text(
                "Vui lòng điền thông tin để tiếp tục",
                style: TextStyle(color: Colors.grey),
              ),
              SizedBox(height: 40),

              // --- Ô NHẬP HỌ TÊN ---
              _buildTextField(
                controller: _nameController,
                label: "Họ và tên",
                icon: Icons.person_outline,
              ),
              SizedBox(height: 20),

              // --- Ô NHẬP SỐ ĐIỆN THOẠI ---
              _buildTextField(
                controller: _phoneController,
                label: "Số điện thoại",
                icon: Icons.phone_android,
                inputType: TextInputType.phone,
              ),
              SizedBox(height: 20),

              // --- Ô NHẬP MẬT KHẨU ---
              _buildTextField(
                controller: _passwordController,
                label: "Mật khẩu",
                icon: Icons.lock_outline,
                isPassword: true,
              ),
              SizedBox(height: 20),

              // --- Ô NHẬP LẠI MẬT KHẨU ---
              _buildTextField(
                controller: _confirmPasswordController,
                label: "Nhập lại mật khẩu",
                icon: Icons.lock_outline,
                isPassword: true,
                // Kiểm tra khớp mật khẩu
                validator: (value) {
                  if (value != _passwordController.text) {
                    return "Mật khẩu không khớp";
                  }
                  return null;
                },
              ),
              SizedBox(height: 40),

              // --- NÚT ĐĂNG KÝ ---
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _handleRegister,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kPrimaryColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(
                    "Đăng Ký",
                    style: TextStyle(fontSize: 18, color: Colors.white),
                  ),
                ),
              ),

              SizedBox(height: 20),

              // --- CHUYỂN QUA ĐĂNG NHẬP ---
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text("Đã có tài khoản? "),
                  GestureDetector(
                    onTap: () {
                      // Quay lại trang đăng nhập
                      Navigator.pop(context);
                    },
                    child: Text(
                      "Đăng nhập ngay",
                      style: TextStyle(
                        color: kPrimaryColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  // Hàm xử lý khi bấm nút Đăng ký
  void _handleRegister() {
    if (_formKey.currentState!.validate()) {
      // 1. Lấy dữ liệu
      String name = _nameController.text;
      String phone = _phoneController.text;
      String pass = _passwordController.text;

      // 2. TODO: Gọi API đăng ký hoặc lưu vào Database ở đây
      print("Đăng ký với: $name - $phone - $pass");

      // 3. Giả lập đăng ký thành công -> Quay về trang Login hoặc vào thẳng Home
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Đăng ký thành công! Vui lòng đăng nhập.")),
      );
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => LoginScreen()),
      );
      // Quay về Login để người dùng đăng nhập lại
    }
  }

  // Widget con để vẽ ô nhập liệu cho gọn code
  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool isPassword = false,
    TextInputType inputType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: isPassword,
      keyboardType: inputType,
      validator:
          validator ??
          (value) {
            if (value == null || value.isEmpty) {
              return "Vui lòng nhập $label";
            }
            return null;
          },
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: kPrimaryColor),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(color: kPrimaryColor, width: 2),
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }
}
