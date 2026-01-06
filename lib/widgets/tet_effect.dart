import 'dart:math';
import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';

class TetEffect extends StatefulWidget {
  final Widget child;

  const TetEffect({Key? key, required this.child}) : super(key: key);

  @override
  _TetEffectState createState() => _TetEffectState();
}

class _TetEffectState extends State<TetEffect> {
  late ConfettiController _controller;

  @override
  void initState() {
    super.initState();
    // 1. TĂNG THỜI GIAN: Chạy trong 10 giây
    _controller = ConfettiController(duration: const Duration(seconds: 15));
    _controller.play();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _buildConfettiItem() {
    return ConfettiWidget(
      confettiController: _controller,
      blastDirection: pi / 2, // Hướng xuống
      // --- CẤU HÌNH SIÊU CHẬM & MƯỢT ---
      maxBlastForce: 0.1, // Lực đẩy gần như bằng 0 (chỉ thả nhẹ ra)
      minBlastForce: 0.05,

      gravity: 0.005, // 2. TRỌNG LỰC CỰC THẤP: Rơi như lông vũ
      particleDrag: 0.05, // 3. SỨC CẢN KHÔNG KHÍ: Giúp kìm hãm tốc độ rơi

      emissionFrequency: 0.007, // Tần suất ra hoa vừa phải, không quá dày
      numberOfParticles: 1, // Ra từng cánh một cho tự nhiên

      shouldLoop: false, // Không lặp lại sau khi hết 10s

      colors: const [
        Color(0xFFFFB7C5), // Hồng phấn
        Color(0xFFF8BBD0), // Hồng pastel
        Color(0xFFF48FB1), // Hồng tươi
      ],
      createParticlePath: drawCherryBlossomPetal,
      minimumSize: const Size(15, 15),
      maximumSize: const Size(
        25,
        25,
      ), // Kích thước to hơn xíu để nhìn rõ độ bay
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,

        // Dàn 5 điểm bắn trải đều màn hình
        Align(
          alignment: Alignment.topCenter,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildConfettiItem(),
              _buildConfettiItem(),
              _buildConfettiItem(),
              _buildConfettiItem(),
              _buildConfettiItem(),
            ],
          ),
        ),
      ],
    );
  }

  Path drawCherryBlossomPetal(Size size) {
    Path path = Path();
    path.moveTo(size.width / 2, size.height);
    path.quadraticBezierTo(0, size.height * 0.3, size.width / 2, 0);
    path.quadraticBezierTo(
      size.width,
      size.height * 0.3,
      size.width / 2,
      size.height,
    );
    path.close();
    return path;
  }
}
