import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../constants.dart';
import '../providers/user_provider.dart';

class EditProfileScreen extends StatefulWidget {
  @override
  _EditProfileScreenState createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Lấy dữ liệu cũ điền vào ô nhập
    final user = Provider.of<UserProvider>(context, listen: false);
    _nameController.text = user.name;
    _phoneController.text = user.phone;
    _addressController.text = user.address;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Chỉnh sửa thông tin"),
        actions: [
          // Nút Lưu
          IconButton(
            icon: Icon(Icons.check),
            onPressed: () {
              // Cập nhật vào Provider
              Provider.of<UserProvider>(context, listen: false).updateProfile(
                _nameController.text,
                _phoneController.text,
                _addressController.text,
              );
              Navigator.pop(context);
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text("Đã lưu thay đổi!")));
            },
          ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.all(20),
        children: [
          TextField(
            controller: _nameController,
            decoration: InputDecoration(
              labelText: "Họ và tên",
              border: OutlineInputBorder(),
            ),
          ),
          SizedBox(height: 20),
          TextField(
            controller: _phoneController,
            decoration: InputDecoration(
              labelText: "Số điện thoại",
              border: OutlineInputBorder(),
            ),
            keyboardType: TextInputType.phone,
          ),
          SizedBox(height: 20),
          TextField(
            controller: _addressController,
            decoration: InputDecoration(
              labelText: "Địa chỉ nhận hàng",
              border: OutlineInputBorder(),
            ),
            maxLines: 3,
          ),
        ],
      ),
    );
  }
}
