import 'package:material_ui/material_ui.dart';

/// Custom vector-based Donara brand emblem representing generosity and care:
/// a warm glowing heart cradled above open giving hands inside a jewel-like
/// teal-and-amber crest.
class DonaraLogo extends StatelessWidget {
  final double size;
  final bool showGlow;

  const DonaraLogo({
    super.key,
    this.size = 112,
    this.showGlow = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          colors: [
            Color(0xFF14B8A6), // Bright Teal
            Color(0xFF0F766E), // Deep Teal
            Color(0xFF0A4F4A), // Forest Teal
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.32),
          width: size * 0.025,
        ),
        boxShadow: showGlow
            ? [
                BoxShadow(
                  color: const Color(0xFF14B8A6).withValues(alpha: 0.45),
                  blurRadius: size * 0.38,
                  spreadRadius: size * 0.02,
                  offset: const Offset(0, 8),
                ),
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.25),
                  blurRadius: size * 0.22,
                  offset: const Offset(0, 10),
                ),
              ]
            : null,
      ),
      child: CustomPaint(
        painter: _DonaraMarkPainter(),
      ),
    );
  }
}

class _DonaraMarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Subtle inner highlight ring
    final ringPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.14)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.018;
    canvas.drawCircle(Offset(w / 2, h / 2), w * 0.41, ringPaint);

    // Warm golden-amber heart mark (representing charity & love)
    final heartPath = Path();
    final hx = w * 0.5;
    final hy = h * 0.44;
    final hs = w * 0.22;

    heartPath.moveTo(hx, hy + hs * 0.65);
    heartPath.cubicTo(
      hx - hs * 1.15,
      hy - hs * 0.05,
      hx - hs * 1.05,
      hy - hs * 0.98,
      hx,
      hy - hs * 0.38,
    );
    heartPath.cubicTo(
      hx + hs * 1.05,
      hy - hs * 0.98,
      hx + hs * 1.15,
      hy - hs * 0.05,
      hx,
      hy + hs * 0.65,
    );
    heartPath.close();

    final heartGlow = Paint()
      ..color = const Color(0xFFFBBF24).withValues(alpha: 0.32)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawPath(heartPath, heartGlow);

    final heartPaint = Paint()
      ..shader = const LinearGradient(
        colors: [
          Color(0xFFFDE68A), // Soft Gold
          Color(0xFFF59E0B), // Warm Amber
          Color(0xFFD97706), // Deep Amber
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromCenter(center: Offset(hx, hy), width: hs * 2, height: hs * 2));
    canvas.drawPath(heartPath, heartPaint);

    // Tiny glossy highlight on the heart
    final shinePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.55)
      ..style = PaintingStyle.fill;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(hx - hs * 0.36, hy - hs * 0.34),
        width: hs * 0.28,
        height: hs * 0.16,
      ),
      shinePaint,
    );

    // Two stylized cradling giving hands beneath the heart
    final handPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.052
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final leftHand = Path()
      ..moveTo(w * 0.24, h * 0.58)
      ..quadraticBezierTo(w * 0.25, h * 0.72, w * 0.45, h * 0.74);

    final rightHand = Path()
      ..moveTo(w * 0.76, h * 0.58)
      ..quadraticBezierTo(w * 0.75, h * 0.72, w * 0.55, h * 0.74);

    canvas.drawPath(leftHand, handPaint);
    canvas.drawPath(rightHand, handPaint);

    // Base arc uniting both hands
    final basePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.032
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCenter(center: Offset(w * 0.5, h * 0.72), width: w * 0.26, height: h * 0.11),
      0.15,
      2.84,
      false,
      basePaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
