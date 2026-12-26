import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';

import '../widgets/donara_logo.dart';

class SplashScreen extends StatefulWidget {
  final VoidCallback? onCompleted;

  const SplashScreen({super.key, this.onCompleted});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _introCtrl;
  late final AnimationController _pulseCtrl;

  late final Animation<double> _logoScale;
  late final Animation<double> _logoFade;
  late final Animation<double> _titleFade;
  late final Animation<Offset> _titleSlide;
  late final Animation<double> _taglineFade;

  @override
  void initState() {
    super.initState();

    _introCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1450),
    );

    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat();

    _logoScale = CurvedAnimation(
      parent: _introCtrl,
      curve: const Interval(0.0, 0.55, curve: Curves.easeOutBack),
    );
    _logoFade = CurvedAnimation(
      parent: _introCtrl,
      curve: const Interval(0.0, 0.4, curve: Curves.easeOut),
    );
    _titleFade = CurvedAnimation(
      parent: _introCtrl,
      curve: const Interval(0.38, 0.78, curve: Curves.easeOut),
    );
    _titleSlide = Tween<Offset>(
      begin: const Offset(0, 0.25),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _introCtrl,
        curve: const Interval(0.38, 0.78, curve: Curves.easeOutCubic),
      ),
    );
    _taglineFade = CurvedAnimation(
      parent: _introCtrl,
      curve: const Interval(0.58, 1.0, curve: Curves.easeOut),
    );

    _introCtrl.forward();
  }

  @override
  void dispose() {
    _introCtrl.dispose();
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Deep emerald-to-teal donation themed gradient background
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF042F2E), // Deep Forest Teal
                  Color(0xFF0F766E), // Signature Emerald Teal
                  Color(0xFF115E59), // Rich Teal
                  Color(0xFF073B3A), // Midnight Pine
                ],
                stops: [0.0, 0.42, 0.72, 1.0],
              ),
            ),
          ),

          // Ambient warm & teal radial glows + subtle floating heart/giving motifs
          AnimatedBuilder(
            animation: _pulseCtrl,
            builder: (context, _) {
              return CustomPaint(
                painter: _DonationBackgroundPainter(phase: _pulseCtrl.value),
              );
            },
          ),

          // Main centered branding content
          SafeArea(
            child: Column(
              children: [
                const Spacer(flex: 3),

                // Pulsing halo rings behind the Donara logo
                SizedBox(
                  width: 210,
                  height: 210,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      AnimatedBuilder(
                        animation: _pulseCtrl,
                        builder: (context, _) {
                          final p1 = _pulseCtrl.value;
                          final p2 = (_pulseCtrl.value + 0.5) % 1.0;
                          return Stack(
                            alignment: Alignment.center,
                            children: [
                              _HaloRing(progress: p1),
                              _HaloRing(progress: p2),
                            ],
                          );
                        },
                      ),
                      FadeTransition(
                        opacity: _logoFade,
                        child: ScaleTransition(
                          scale: _logoScale,
                          child: const DonaraLogo(size: 124),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),

                // App name
                SlideTransition(
                  position: _titleSlide,
                  child: FadeTransition(
                    opacity: _titleFade,
                    child: const Text(
                      'Donara',
                      style: TextStyle(
                        fontSize: 44,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        letterSpacing: 1.2,
                        shadows: [
                          Shadow(
                            color: Colors.black26,
                            blurRadius: 16,
                            offset: Offset(0, 6),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                // Tagline badge
                FadeTransition(
                  opacity: _taglineFade,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.22),
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.favorite_rounded,
                          size: 14,
                          color: Color(0xFFFCD34D),
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Empowering Generosity',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFFE6FFFA),
                            letterSpacing: 0.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const Spacer(flex: 3),

                // Subtle bottom loader & footer
                FadeTransition(
                  opacity: _taglineFade,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 34),
                    child: Column(
                      children: [
                        AnimatedBuilder(
                          animation: _pulseCtrl,
                          builder: (context, _) {
                            return Row(
                              mainAxisSize: MainAxisSize.min,
                              children: List.generate(3, (i) {
                                final shift =
                                    (_pulseCtrl.value * 2 * math.pi) - (i * 0.9);
                                final active = (math.sin(shift) + 1) / 2;
                                return Container(
                                  margin:
                                      const EdgeInsets.symmetric(horizontal: 4),
                                  width: 7 + (active * 5),
                                  height: 7,
                                  decoration: BoxDecoration(
                                    color: Color.lerp(
                                      Colors.white.withValues(alpha: 0.35),
                                      const Color(0xFFFCD34D),
                                      active,
                                    ),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                );
                              }),
                            );
                          },
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'TRACK  •  GIVE  •  INSPIRE',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 2.2,
                            color: Colors.white.withValues(alpha: 0.58),
                          ),
                        ),
                      ],
                    ),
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

class _HaloRing extends StatelessWidget {
  final double progress;
  const _HaloRing({required this.progress});

  @override
  Widget build(BuildContext context) {
    final size = 126 + (progress * 82);
    final opacity = (1.0 - progress).clamp(0.0, 1.0) * 0.28;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: const Color(0xFFFCD34D).withValues(alpha: opacity),
          width: 2,
        ),
      ),
    );
  }
}

class _DonationBackgroundPainter extends CustomPainter {
  final double phase;
  const _DonationBackgroundPainter({required this.phase});

  void _drawSoftHeart(Canvas canvas, Offset center, double size, Color color) {
    final path = Path()
      ..moveTo(center.dx, center.dy + size * 0.65)
      ..cubicTo(
        center.dx - size * 1.1,
        center.dy - size * 0.05,
        center.dx - size * 1.0,
        center.dy - size * 0.95,
        center.dx,
        center.dy - size * 0.36,
      )
      ..cubicTo(
        center.dx + size * 1.0,
        center.dy - size * 0.95,
        center.dx + size * 1.1,
        center.dy - size * 0.05,
        center.dx,
        center.dy + size * 0.65,
      )
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Warm golden ambient glow near top-right
    final amberGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFF59E0B).withValues(alpha: 0.22),
          const Color(0xFFF59E0B).withValues(alpha: 0.0),
        ],
      ).createShader(
        Rect.fromCircle(center: Offset(w * 0.85, h * 0.16), radius: w * 0.62),
      );
    canvas.drawCircle(Offset(w * 0.85, h * 0.16), w * 0.62, amberGlow);

    // Bright teal ambient glow near center-left
    final tealGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFF2DD4BF).withValues(alpha: 0.2),
          const Color(0xFF2DD4BF).withValues(alpha: 0.0),
        ],
      ).createShader(
        Rect.fromCircle(center: Offset(w * 0.12, h * 0.72), radius: w * 0.65),
      );
    canvas.drawCircle(Offset(w * 0.12, h * 0.72), w * 0.65, tealGlow);

    // Gentle concentric charity wave curves along the bottom
    final wavePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.06)
      ..style = PaintingStyle.fill;

    final wave1 = Path()
      ..moveTo(0, h * 0.82)
      ..quadraticBezierTo(w * 0.28, h * 0.74, w * 0.56, h * 0.83)
      ..quadraticBezierTo(w * 0.82, h * 0.91, w, h * 0.80)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(wave1, wavePaint);

    final wave2 = Path()
      ..moveTo(0, h * 0.88)
      ..quadraticBezierTo(w * 0.32, h * 0.94, w * 0.68, h * 0.86)
      ..quadraticBezierTo(w * 0.86, h * 0.82, w, h * 0.87)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      wave2,
      Paint()..color = Colors.white.withValues(alpha: 0.045),
    );

    // Subtle floating hearts representing community donations
    final drift = math.sin(phase * 2 * math.pi) * 6;
    _drawSoftHeart(
      canvas,
      Offset(w * 0.14, h * 0.18 + drift),
      18,
      Colors.white.withValues(alpha: 0.07),
    );
    _drawSoftHeart(
      canvas,
      Offset(w * 0.86, h * 0.28 - drift),
      22,
      const Color(0xFFFCD34D).withValues(alpha: 0.1),
    );
    _drawSoftHeart(
      canvas,
      Offset(w * 0.20, h * 0.64 - drift * 0.8),
      15,
      const Color(0xFFFCD34D).withValues(alpha: 0.09),
    );
    _drawSoftHeart(
      canvas,
      Offset(w * 0.82, h * 0.70 + drift * 0.9),
      26,
      Colors.white.withValues(alpha: 0.06),
    );
    _drawSoftHeart(
      canvas,
      Offset(w * 0.48, h * 0.11 + drift * 0.5),
      12,
      Colors.white.withValues(alpha: 0.06),
    );

    // Delicate geometric sparkles (dots) across the canvas
    final dotPaint = Paint()..color = Colors.white.withValues(alpha: 0.18);
    final amberDot = Paint()
      ..color = const Color(0xFFFCD34D).withValues(alpha: 0.28);

    canvas.drawCircle(Offset(w * 0.28, h * 0.22), 2.5, dotPaint);
    canvas.drawCircle(Offset(w * 0.72, h * 0.14), 3.0, amberDot);
    canvas.drawCircle(Offset(w * 0.10, h * 0.45), 2.2, amberDot);
    canvas.drawCircle(Offset(w * 0.91, h * 0.50), 2.8, dotPaint);
    canvas.drawCircle(Offset(w * 0.34, h * 0.78), 2.0, dotPaint);
    canvas.drawCircle(Offset(w * 0.66, h * 0.80), 2.6, amberDot);
  }

  @override
  bool shouldRepaint(covariant _DonationBackgroundPainter oldDelegate) =>
      oldDelegate.phase != phase;
}
