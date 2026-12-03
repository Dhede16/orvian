import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class CustomQrWidget extends StatelessWidget {
  final double size;

  const CustomQrWidget({super.key, this.size = 200});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size(size - 32, size - 32),
            painter: _QrPainter(),
          ),
          // Center ORVIAN Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.primary, width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 4,
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: const [
                Icon(Icons.hub_rounded, size: 14, color: AppColors.primary),
                SizedBox(width: 4),
                Text(
                  'ORVIAN',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                    color: AppColors.primary,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QrPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF0F172A)
      ..style = PaintingStyle.fill;

    final step = size.width / 15;

    // Corner Finder Patterns (Top-Left, Top-Right, Bottom-Left)
    _drawFinder(canvas, 0, 0, step, paint);
    _drawFinder(canvas, size.width - (5 * step), 0, step, paint);
    _drawFinder(canvas, 0, size.height - (5 * step), step, paint);

    // Random-looking deterministic data blocks for realistic look
    final pattern = [
      [2, 6], [3, 6], [4, 6], [6, 2], [6, 3], [6, 4],
      [8, 1], [9, 1], [10, 1], [8, 3], [10, 3],
      [1, 8], [3, 8], [5, 8], [8, 8], [9, 8],
      [12, 6], [13, 6], [12, 7], [14, 8],
      [2, 10], [4, 10], [6, 10], [8, 10], [10, 10], [12, 10],
      [1, 12], [3, 12], [5, 12], [8, 12], [9, 12], [11, 12], [13, 12],
      [7, 13], [8, 14], [10, 13], [12, 14], [14, 13],
    ];

    for (var p in pattern) {
      final x = p[0] * step;
      final y = p[1] * step;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, y, step * 0.9, step * 0.9),
          const Radius.circular(2),
        ),
        paint,
      );
    }
  }

  void _drawFinder(Canvas canvas, double x, double y, double step, Paint paint) {
    // Outer box (5x5)
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x, y, step * 5, step * 5),
        const Radius.circular(6),
      ),
      paint,
    );

    // Inner white cutout (3x3)
    final whitePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x + step, y + step, step * 3, step * 3),
        const Radius.circular(4),
      ),
      whitePaint,
    );

    // Inner solid dot (1.5x1.5)
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x + (step * 1.5), y + (step * 1.5), step * 2, step * 2),
        const Radius.circular(3),
      ),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

