import 'dart:math' as math;
import 'package:flutter/material.dart';

// Toy Story inspired colors and background painter.
const Color _skyBlue = Color(0xFF66B3FF);
const Color _skyBlueDark = Color(0xFF2E86FF);
const Color _cloudWhite = Color(0xFFFFFFFF);
const Color _sheriffYellow = Color(0xFFFFD54F);
const Color _woodyBrown = Color(0xFF6D4C41);

class ToyStoryBackground extends StatefulWidget {
  final Widget child;
  const ToyStoryBackground({required this.child, super.key});

  @override
  State<ToyStoryBackground> createState() => _ToyStoryBackgroundState();
}

class _ToyStoryBackgroundState extends State<ToyStoryBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(seconds: 20),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _SkyPainter(cloudOffset: _animationController.value),
              ),
            ),
            Positioned.fill(child: widget.child),
          ],
        );
      },
    );
  }
}

class _SkyPainter extends CustomPainter {
  final double cloudOffset;
  
  _SkyPainter({this.cloudOffset = 0.0});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    // Sky gradient
    final skyPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [_skyBlueDark, _skyBlue],
      ).createShader(rect);
    canvas.drawRect(rect, skyPaint);

    // Simple stylized clouds
    final cloudPaint = Paint()..color = _cloudWhite;

    void drawCloud(double x, double y, double scale) {
      final r = 20.0 * scale;
      canvas.drawCircle(Offset(x, y), r * 0.9, cloudPaint);
      canvas.drawCircle(Offset(x + r * 0.8, y - r * 0.2), r * 0.8, cloudPaint);
      canvas.drawCircle(Offset(x + r * 1.6, y), r * 0.9, cloudPaint);
      canvas.drawOval(Rect.fromLTWH(x - r, y, r * 2.6, r), cloudPaint);
    }

    // Calculate cloud positions with animation offset
    final offset = cloudOffset * size.width * 0.6;
    
    drawCloud((size.width * 0.15 + offset) % (size.width + 100) - 50, size.height * 0.18, 2.0);
    drawCloud((size.width * 0.55 + offset * 0.8) % (size.width + 100) - 50, size.height * 0.12, 1.6);
    drawCloud((size.width * 0.85 + offset * 1.2) % (size.width + 100) - 50, size.height * 0.22, 1.4);
    drawCloud((size.width * 0.35 + offset * 0.5) % (size.width + 100) - 50, size.height * 0.35, 1.2);

    // Sheriff star (simple five-point star) at top-right
    final starCenter = Offset(size.width - 60, 60);
    final starPaint = Paint()..color = _sheriffYellow;
    final path = Path();
    const spikes = 5;
    final outer = 14.0;
    final inner = 6.0;
    for (int i = 0; i < spikes * 2; i++) {
      final isOuter = i % 2 == 0;
      final r = isOuter ? outer : inner;
      final angle = (i * math.pi) / spikes;
      final x = starCenter.dx + r * math.cos(angle);
      final y = starCenter.dy + r * math.sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    canvas.drawPath(path, starPaint);

    // Draw forest/grass at the bottom
    _drawForest(canvas, size, cloudOffset);
  }

  void _drawForest(Canvas canvas, Size size, double animOffset) {
    final grassHeight = size.height * 0.25;
    final grassY = size.height - grassHeight;

    // Grass background (green)
    final grassPaint = Paint()..color = const Color(0xFF2D5016);
    canvas.drawRect(
      Rect.fromLTWH(0, grassY, size.width, grassHeight),
      grassPaint,
    );

    // Draw animated grass blades
    final grassBladePaint = Paint()..color = const Color(0xFF4CAF50);
    for (double x = 0; x < size.width; x += 15) {
      final wave = math.sin((x / size.width + animOffset) * math.pi * 2) * 8;
      final baseY = grassY + 10;
      
      // Draw grass blade shape
      final path = Path();
      path.moveTo(x, baseY);
      path.lineTo(x - 3 + wave, baseY - 20);
      path.lineTo(x + 3 + wave, baseY - 20);
      path.close();
      canvas.drawPath(path, grassBladePaint);
    }

    // Draw trees
    _drawTrees(canvas, size, grassY, animOffset);
  }

  void _drawTrees(Canvas canvas, Size size, double grassY, double animOffset) {
    // Tree 1 (left)
    _drawTree(canvas, size.width * 0.15, grassY, 1.0, animOffset);
    
    // Tree 2 (center-left)
    _drawTree(canvas, size.width * 0.35, grassY, 0.8, animOffset + 0.2);
    
    // Tree 3 (center-right)
    _drawTree(canvas, size.width * 0.65, grassY, 1.2, animOffset + 0.4);
    
    // Tree 4 (right)
    _drawTree(canvas, size.width * 0.85, grassY, 0.9, animOffset + 0.6);
  }

  void _drawTree(Canvas canvas, double x, double grassY, double scale, double animOffset) {
    final trunkPaint = Paint()..color = _woodyBrown;
    final leafPaint = Paint()..color = const Color(0xFF558B2F);

    // Tree trunk
    canvas.drawRect(
      Rect.fromLTWH(x - 8 * scale, grassY - 60 * scale, 16 * scale, 60 * scale),
      trunkPaint,
    );

    // Animated tree foliage (leaves move with wave)
    final leafWave = math.sin((animOffset * math.pi * 2) + (x / 100)) * 3;
    
    // Main foliage circle
    canvas.drawCircle(
      Offset(x + leafWave, grassY - 70 * scale),
      35 * scale,
      leafPaint,
    );
    
    // Additional foliage for fullness
    canvas.drawCircle(
      Offset(x - 15 * scale + leafWave * 0.5, grassY - 50 * scale),
      25 * scale,
      leafPaint,
    );
    canvas.drawCircle(
      Offset(x + 15 * scale + leafWave * 0.7, grassY - 50 * scale),
      25 * scale,
      leafPaint,
    );
  }

  @override
  bool shouldRepaint(_SkyPainter oldDelegate) => oldDelegate.cloudOffset != cloudOffset;
}

class ToyStoryTheme {
  static ThemeData get theme {
    return ThemeData(
      primaryColor: _skyBlueDark,
      colorScheme: ColorScheme.fromSwatch(primarySwatch: Colors.blue)
          .copyWith(secondary: _sheriffYellow),
      scaffoldBackgroundColor: Colors.transparent,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        titleTextStyle: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 20,
        ),
        iconTheme: IconThemeData(color: Colors.white),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: _sheriffYellow,
        foregroundColor: Colors.brown,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: _sheriffYellow,
          foregroundColor: _woodyBrown,
        ),
      ),
    );
  }
}
