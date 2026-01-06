import 'package:flutter/material.dart';

class UserProvider extends ChangeNotifier {
  // 1. Trạng thái: Mặc định là chưa đăng nhập
  bool _isLoggedIn = false;

  // 2. Thông tin người dùng (Giả lập dữ liệu mẫu)
  String _name = "";
  String _phone = "";
  String _address = "";
  String _avatar = "https://i.pravatar.cc/300"; // Ảnh đại diện mặc định

  // 3. Các hàm lấy dữ liệu (Getter)
  bool get isLoggedIn => _isLoggedIn;
  String get name => _name;
  String get phone => _phone;
  String get address => _address;
  String get avatar => _avatar;

  // 4. Hành động: ĐĂNG NHẬP
  void login(String phone, String password) {
    // Giả lập login thành công
    _isLoggedIn = true;
    _name = "Nguyễn Văn Hải";
    _phone = phone; // Lấy số điện thoại người dùng vừa nhập
    _address = "77 Nguyễn Huệ, Huế"; // Giả sử server trả về địa chỉ này

    notifyListeners(); // Báo cho toàn App biết là "Có người đăng nhập rồi!"
  }

  // 5. Hành động: ĐĂNG XUẤT
  void logout() {
    _isLoggedIn = false;
    _name = "";
    _phone = "";
    _address = "";
    notifyListeners();
  }

  // 6. Hành động: CẬP NHẬT PROFILE
  void updateProfile(String newName, String newPhone, String newAddress) {
    _name = newName;
    _phone = newPhone;
    _address = newAddress;
    notifyListeners();
  }
}
