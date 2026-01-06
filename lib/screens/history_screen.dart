import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../constants.dart'; // File chứa kPrimaryColor
import '../providers/user_provider.dart';
import '../providers/order_provider.dart';

class OrderHistoryScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final orderProvider = Provider.of<OrderProvider>(context);

    // 1. Lấy và sắp xếp danh sách
    List<OrderItem> myOrders = orderProvider.getOrdersByUser(
      userProvider.phone,
    );
    myOrders.sort((a, b) => b.dateTime.compareTo(a.dateTime));

    return Scaffold(
      // Màu nền xám pha chút xanh cực nhạt tạo cảm giác sạch sẽ
      backgroundColor: Color(0xFFF7F9FC),
      appBar: AppBar(
        title: Text(
          "Lịch sử đơn hàng",
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.w700,
            fontSize: 20,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: Colors.black87),
        surfaceTintColor: Colors.transparent, // Bỏ tint khi scroll
      ),
      body: myOrders.isEmpty
          ? _buildEmptyState(context)
          : ListView.builder(
              padding: EdgeInsets.fromLTRB(16, 20, 16, 40),
              itemCount: myOrders.length,
              itemBuilder: (ctx, i) {
                // Thêm Animation trượt nhẹ khi hiển thị
                return TweenAnimationBuilder(
                  duration: Duration(
                    milliseconds: 300 + (i * 100),
                  ), // Delay từng item
                  tween: Tween<double>(begin: 0, end: 1),
                  curve: Curves.easeOutQuad,
                  builder: (context, double value, child) {
                    return Transform.translate(
                      offset: Offset(0, 50 * (1 - value)), // Trượt từ dưới lên
                      child: Opacity(
                        opacity: value,
                        child: _buildOrderCard(context, myOrders[i]),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }

  // --- WIDGET: THẺ ĐƠN HÀNG (STYLE MỚI) ---
  Widget _buildOrderCard(BuildContext context, var order) {
    final currencyFormatter = NumberFormat('#,###', 'vi_VN');
    final dateFormatter = DateFormat('dd/MM/yyyy • HH:mm');

    return Container(
      margin: EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24), // Bo góc mềm mại hơn (24)
        boxShadow: [
          BoxShadow(
            color: Colors.blueGrey.withOpacity(
              0.06,
            ), // Màu bóng xanh xám hiện đại
            offset: Offset(0, 8),
            blurRadius: 20, // Độ nhòe lớn tạo cảm giác lơ lửng
            spreadRadius: -5,
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. HEADER: Icon, Mã đơn & Trạng thái
                Row(
                  children: [
                    // Icon nằm trong hình tròn
                    Container(
                      padding: EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: kPrimaryColor.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.receipt_rounded,
                        color: kPrimaryColor,
                        size: 20,
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Đơn hàng #${order.id.length > 6 ? order.id.substring(order.id.length - 6).toUpperCase() : order.id}",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Colors.black87,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            dateFormatter.format(order.dateTime),
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[500],
                            ),
                          ),
                        ],
                      ),
                    ),
                    _buildStatusBadge(order.status),
                  ],
                ),

                SizedBox(height: 20),

                // 2. BODY: KHỐI DANH SÁCH SẢN PHẨM (Được gom nhóm vào khung xám)
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Color(
                      0xFFF8F9FA,
                    ), // Màu nền xám rất nhạt bên trong card
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: order.products.map<Widget>((productName) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8.0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(top: 6.0),
                              child: Icon(
                                Icons.circle,
                                size: 5,
                                color: Colors.grey[400],
                              ),
                            ),
                            SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                productName,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.black87,
                                  fontWeight: FontWeight.w500,
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),

                SizedBox(height: 20),

                // 3. FOOTER: TỔNG TIỀN
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Tổng thanh toán",
                      style: TextStyle(color: Colors.grey[600], fontSize: 14),
                    ),
                    Text(
                      "${currencyFormatter.format(order.amount)} đ",
                      style: TextStyle(
                        color: kPrimaryColor,
                        fontSize: 18,
                        fontWeight: FontWeight.w800, // Chữ dày hơn để nhấn mạnh
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Nút "Đặt lại" hoặc "Chi tiết" (Option thêm cho đẹp)
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: Colors.grey[100]!)),
            ),
            child: Center(
              child: Text(
                "Xem chi tiết",
                style: TextStyle(
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- WIDGET: TRẠNG THÁI (BADGE STYLE MỀM) ---
  Widget _buildStatusBadge(String status) {
    Color color;
    Color bgColor;

    switch (status) {
      case "Đã giao":
        color = Color(0xFF27AE60); // Xanh lá đậm hiện đại
        bgColor = Color(0xFFEAFAF1); // Xanh lá pastel
        break;
      case "Đang giao hàng":
        color = Color(0xFF2980B9);
        bgColor = Color(0xFFEBF5FB);
        break;
      case "Đã hủy":
        color = Color(0xFFC0392B);
        bgColor = Color(0xFFF9EBEA);
        break;
      default:
        color = Color(0xFFD35400);
        bgColor = Color(0xFFFDEBD0);
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(30), // Bo tròn như viên thuốc
      ),
      child: Text(
        status,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  // --- WIDGET: EMPTY STATE ---
  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: EdgeInsets.all(30),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  blurRadius: 20,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: Icon(
              Icons.receipt_long_rounded,
              size: 60,
              color: kPrimaryColor.withOpacity(0.5),
            ),
          ),
          SizedBox(height: 25),
          Text(
            "Chưa có đơn hàng nào",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              "Bạn chưa mua món nào cả. Hãy đặt món ngay để lấp đầy dạ dày nhé!",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[500], height: 1.5),
            ),
          ),
          SizedBox(height: 30),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(),
            style: ElevatedButton.styleFrom(
              backgroundColor: kPrimaryColor,
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(horizontal: 40, vertical: 15),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
              elevation: 5,
              shadowColor: kPrimaryColor.withOpacity(0.4),
            ),
            child: Text(
              "Đặt món ngay",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
