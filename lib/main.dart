import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';

// --- CÁC PROVIDER ---
import './providers/product_provider.dart';
import './providers/cart_provider.dart';
import 'package:mini_mart_v2/providers/user_provider.dart';
import './providers/order_provider.dart'; // <--- 1. ĐÃ THÊM IMPORT NÀY

// --- MÀN HÌNH & WIDGET ---
import './screens/home_screen.dart';
import './widgets/tet_effect.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // MultiProvider giúp dùng nhiều Provider cùng lúc
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (ctx) => ProductProvider()),
        ChangeNotifierProvider(create: (ctx) => CartProvider()),
        ChangeNotifierProvider(create: (_) => UserProvider()),

        // --- 2. ĐÃ THÊM ORDER PROVIDER VÀO ĐÂY ---
        ChangeNotifierProvider(create: (_) => OrderProvider()),
      ],
      child: MaterialApp(
        title: 'Chợ Nhà',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.orange,
          textTheme: GoogleFonts.poppinsTextTheme(),
        ),

        // --- HIỆU ỨNG CHẠY TOÀN APP ---
        builder: (context, child) {
          return TetEffect(child: child!);
        },

        home: HomeScreen(),
      ),
    );
  }
}
