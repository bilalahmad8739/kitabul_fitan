import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

class IslamicBorderWidget extends StatelessWidget {
  final Color borderColor;
  final Widget? child;
  final double width;
  final double height;

  const IslamicBorderWidget({
    super.key,
    this.borderColor = AppColors.secondary,
    this.child,
    this.width = 500,
    this.height = 650,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(
        painter: IslamicBorderPainter(borderColor: borderColor),
        child: Padding(
          padding: const EdgeInsets.all(45),
          child: child,
        ),
      ),
    );
  }
}

class IslamicBorderPainter extends CustomPainter {
  final Color borderColor;

  IslamicBorderPainter({required this.borderColor});

  late Paint _paint;

  @override
  void paint(Canvas canvas, Size size) {
    _paint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    final double w = size.width;
    final double h = size.height;

    _drawFrames(canvas, size);
    _drawCornerOrnament(canvas, 30, 30);
    _drawCornerOrnament(canvas, w - 30, 30, flipX: true);
    _drawCornerOrnament(canvas, 30, h - 30, flipY: true);
    _drawCornerOrnament(canvas, w - 30, h - 30, flipX: true, flipY: true);

    _drawTopBottomCenterOrnament(canvas, w / 2, 30);
    _drawTopBottomCenterOrnament(canvas, w / 2, h - 30);
    _drawLeftRightCenterOrnament(canvas, 30, h / 2);
    _drawLeftRightCenterOrnament(canvas, w - 30, h / 2);

    _drawEdgeDiamonds(canvas, size);
  }

  void _drawFrames(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    // Outer border
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(12, 12, w - 24, h - 24),
        const Radius.circular(2),
      ),
      _paint..strokeWidth = 1.2,
    );

    // Outer border second line
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(16, 16, w - 32, h - 32),
        const Radius.circular(1),
      ),
      _paint..strokeWidth = 0.5,
    );

    // Inner bold border
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(28, 28, w - 56, h - 56),
        const Radius.circular(1),
      ),
      _paint..strokeWidth = 2.2,
    );

    // Inner border inner line
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(32, 32, w - 64, h - 64),
        const Radius.circular(1),
      ),
      _paint..strokeWidth = 0.6,
    );

    // Content dashed guide
    canvas.drawRect(
      Rect.fromLTWH(40, 40, w - 80, h - 80),
      Paint()
        ..color = borderColor.withOpacity(0.3)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.3,
    );
  }

  void _drawCornerOrnament(Canvas canvas, double cx, double cy,
      {bool flipX = false, bool flipY = false}) {
    canvas.save();
    canvas.translate(cx, cy);
    canvas.scale(flipX ? -1 : 1, flipY ? -1 : 1);

    final fill = Paint()
      ..color = borderColor
      ..style = PaintingStyle.fill;
    final stroke = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5;

    // Box outline
    canvas.drawRect(const Rect.fromLTWH(0, 0, 30, 30), stroke);

    // Diamond fill
    final diamondPath = Path()
      ..moveTo(15, 2)
      ..lineTo(28, 15)
      ..lineTo(15, 28)
      ..lineTo(2, 15)
      ..close();
    canvas.drawPath(diamondPath, fill);

    // Center hole
    canvas.drawCircle(const Offset(15, 15), 3,
        Paint()..color = Colors.white..style = PaintingStyle.fill);
    canvas.drawCircle(const Offset(15, 15), 1.5, fill);

    // Petals
    final petalPaths = [
      'M0,0 Q10,5 15,2 Q5,10 0,0',
      'M30,0 Q25,10 28,15 Q20,5 30,0',
      'M30,30 Q20,25 15,28 Q25,20 30,30',
      'M0,30 Q5,20 2,15 Q10,25 0,30',
    ];

    for (final d in petalPaths) {
      final path = _parsePath(d);
      canvas.drawPath(path, fill);
    }

    canvas.restore();
  }

  void _drawTopBottomCenterOrnament(Canvas canvas, double cx, double cy) {
    final fill = Paint()
      ..color = borderColor
      ..style = PaintingStyle.fill;
    final stroke = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;

    // Diamond
    final diamond = Path()
      ..moveTo(cx, cy - 14)
      ..lineTo(cx + 14, cy)
      ..lineTo(cx, cy + 14)
      ..lineTo(cx - 14, cy)
      ..close();
    canvas.drawPath(diamond, fill);

    // Center circle
    canvas.drawCircle(Offset(cx, cy), 5,
        Paint()..color = Colors.white..style = PaintingStyle.fill);
    canvas.drawCircle(Offset(cx, cy), 2.5, fill);

    // Lines left & right
    canvas.drawLine(Offset(cx - 60, cy), Offset(cx - 16, cy), stroke);
    canvas.drawLine(Offset(cx + 16, cy), Offset(cx + 60, cy), stroke);

    // Dots
    for (final dx in [-60.0, -40.0, 40.0, 60.0]) {
      final r = dx.abs() == 60 ? 2.5 : 1.5;
      canvas.drawCircle(Offset(cx + dx, cy), r, fill);
    }
  }

  void _drawLeftRightCenterOrnament(Canvas canvas, double cx, double cy) {
    final fill = Paint()
      ..color = borderColor
      ..style = PaintingStyle.fill;
    final stroke = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;

    // Diamond
    final diamond = Path()
      ..moveTo(cx - 14, cy)
      ..lineTo(cx, cy - 14)
      ..lineTo(cx + 14, cy)
      ..lineTo(cx, cy + 14)
      ..close();
    canvas.drawPath(diamond, fill);

    // Center circle
    canvas.drawCircle(Offset(cx, cy), 5,
        Paint()..color = Colors.white..style = PaintingStyle.fill);
    canvas.drawCircle(Offset(cx, cy), 2.5, fill);

    // Lines up & down
    canvas.drawLine(Offset(cx, cy - 60), Offset(cx, cy - 16), stroke);
    canvas.drawLine(Offset(cx, cy + 16), Offset(cx, cy + 60), stroke);

    // Dots
    for (final dy in [-60.0, -40.0, 40.0, 60.0]) {
      final r = dy.abs() == 60 ? 2.5 : 1.5;
      canvas.drawCircle(Offset(cx, cy + dy), r, fill);
    }
  }

  void _drawEdgeDiamonds(Canvas canvas, Size size) {
    final fill = Paint()
      ..color = borderColor
      ..style = PaintingStyle.fill;

    final double w = size.width;
    final double h = size.height;

    // Top & bottom edge diamonds
    for (final x in [100.0, 140.0, 180.0, w - 140, w - 100]) {
      _drawSmallDiamond(canvas, x, 24, fill);
      _drawSmallDiamond(canvas, x, h - 24, fill);
    }

    // Left & right edge diamonds
    for (final y in [140.0, 200.0, 260.0, h - 260, h - 200, h - 140]) {
      _drawSmallDiamond(canvas, 20, y, fill);
      _drawSmallDiamond(canvas, w - 20, y, fill);
    }
  }

  void _drawSmallDiamond(Canvas canvas, double cx, double cy, Paint fill) {
    final path = Path()
      ..moveTo(cx, cy - 4)
      ..lineTo(cx + 4, cy)
      ..lineTo(cx, cy + 4)
      ..lineTo(cx - 4, cy)
      ..close();
    canvas.drawPath(path, fill);
  }

  // Simple path parser for M, Q, L, Z commands
  Path _parsePath(String d) {
    final path = Path();
    final parts = d.split(RegExp(r'(?=[MLQZ])'));
    for (final part in parts) {
      if (part.isEmpty) continue;
      final cmd = part[0];
      final nums = RegExp(r'-?[\d.]+')
          .allMatches(part)
          .map((m) => double.parse(m.group(0)!))
          .toList();
      switch (cmd) {
        case 'M':
          path.moveTo(nums[0], nums[1]);
          break;
        case 'L':
          path.lineTo(nums[0], nums[1]);
          break;
        case 'Q':
          path.quadraticBezierTo(nums[0], nums[1], nums[2], nums[3]);
          break;
        case 'Z':
          path.close();
          break;
      }
    }
    return path;
  }

  @override
  bool shouldRepaint(IslamicBorderPainter oldDelegate) =>
      oldDelegate.borderColor != borderColor;
}
