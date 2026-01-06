import 'package:flutter/material.dart';

// 1. Cấu trúc một đơn hàng
class OrderItem {
  final String id;
  final String userId; // <--- CÁI NÀY ĐỂ ĐỊNH DANH NGƯỜI MUA
  final double amount;
  final List<String> products;
  final DateTime dateTime;
  final String status;

  OrderItem({
    required this.id,
    required this.userId, // Bắt buộc phải có userId khi tạo đơn
    required this.amount,
    required this.products,
    required this.dateTime,
    this.status = "Đang giao hàng",
  });
}

// 2. Class quản lý
class OrderProvider with ChangeNotifier {
  // Kho chứa tất cả đơn hàng của TẤT CẢ mọi người
  List<OrderItem> _items = [
    // Dữ liệu mẫu (Mock data) cho 1 số điện thoại cụ thể để test
    OrderItem(
      id: 'DH001',
      userId: '0327277791', // Nếu bạn đăng nhập sđt này sẽ thấy đơn này
      amount: 250000,
      products: ['Bánh mì', 'Sữa tươi'],
      dateTime: DateTime.now().subtract(Duration(days: 1)),
      status: 'Đã giao',
    ),
  ];

  // --- HÀM 1: LẤY ĐƠN HÀNG CỦA 1 NGƯỜI CỤ THỂ ---
  List<OrderItem> getOrdersByUser(String phoneOfUser) {
    // Lọc trong kho _items, chỉ lấy cái nào có userId trùng với phoneOfUser
    return _items.where((order) => order.userId == phoneOfUser).toList()..sort(
      (a, b) => b.dateTime.compareTo(a.dateTime),
    ); // Sắp xếp mới nhất lên đầu
  }

  // --- HÀM 2: TẠO ĐƠN HÀNG MỚI ---
  void addOrder(String phoneOfUser, List<String> cartProducts, double total) {
    _items.insert(
      0,
      OrderItem(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        userId: phoneOfUser, // Gắn số điện thoại người mua vào đơn hàng
        amount: total,
        products: cartProducts,
        dateTime: DateTime.now(),
      ),
    );
    notifyListeners(); // Báo giao diện cập nhật
  }
}
