import 'package:flutter/material.dart';

// --- MÀU SẮC GIAO DIỆN SENDO FARM ---
const kPrimaryColor = Color(0xFFD32F2F); // Màu đỏ chủ đạo
const kSecondaryColor = Color(
  0xFF4CAF50,
); // Màu xanh lá (Nút cộng, giá tiền...)
const kBackgroundColor = Color(0xFFF5F5F5); // Màu nền xám nhạt
const kYellowColor = Color(0xFFFFC107); // Màu vàng (Sao đánh giá)

// --- THÔNG TIN TÀI KHOẢN NHẬN TIỀN (VietQR) ---
// Mã ngân hàng (VD: MB, VCB, TECHCOMBANK, VPB, ACB...)
// Tra cứu mã tại: https://api.vietqr.io/v2/banks
const kBankId = 'MB';
const kAccountNo = '8634567890'; // Thay số tài khoản của bạn vào đây
const kAccountName = 'NGUYEN VAN HAI'; // Tên chủ tài khoản
const kTemplateQR =
    'compact2'; // Mẫu giao diện QR (compact, compact2, qr_only...)
