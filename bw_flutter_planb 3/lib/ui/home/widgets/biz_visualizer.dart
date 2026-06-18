// Plan B visualizer — SVG-style CustomPainter with circuit aesthetic
import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../../../domain/entities/business.dart';
import '../../../core/theme/app_theme.dart';

class BizVisualizer extends StatefulWidget {
  final BusinessType bizType;
  const BizVisualizer({super.key, required this.bizType});
  @override
  State<BizVisualizer> createState() => _BizVisualizerState();
}

class _BizVisualizerState extends State<BizVisualizer>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(seconds: 16))
      ..repeat();
    _anim = Tween<double>(begin: 0, end: 1).animate(_ctrl);
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  Color _bizColor(BusinessType t) {
    final ext = BwThemeExtension.of(context);
    return switch (t) {
      BusinessType.coffeeShop   => ext.accentAmber,
      BusinessType.foodTruck    => ext.downColor,
      BusinessType.restaurant   => ext.upColor,
      BusinessType.bubbleTea    => const Color(0xFFD946EF),
      BusinessType.sneakerStore => const Color(0xFFF97316),
      BusinessType.candyShop    => const Color(0xFFEC4899),
    };
  }

  @override
  Widget build(BuildContext context) {
    final ext = BwThemeExtension.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bizColor = _bizColor(widget.bizType);

    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Container(
        height: 110,
        decoration: BoxDecoration(
          border: Border.all(color: ext.border2),
          color: ext.glass1,
        ),
        child: AnimatedBuilder(
          animation: _anim,
          builder: (_, __) => CustomPaint(
            painter: _VizPainter(
              t: _anim.value,
              bizColor: bizColor,
              ext: ext,
              isDark: isDark,
            ),
            size: const Size(double.infinity, 110),
          ),
        ),
      ),
    );
  }
}

class _VizPainter extends CustomPainter {
  final double t;
  final Color bizColor;
  final BwThemeExtension ext;
  final bool isDark;

  const _VizPainter({required this.t, required this.bizColor,
    required this.ext, required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width; final h = size.height;
    final paint = Paint();

    // Grid lines
    paint.color = (isDark ? Colors.white : Colors.black).withOpacity(0.04);
    paint.strokeWidth = 0.5;
    for (double x = 0; x < w; x += 20) {
      canvas.drawLine(Offset(x, 0), Offset(x, h), paint);
    }
    for (double y = 0; y < h; y += 20) {
      canvas.drawLine(Offset(0, y), Offset(w, y), paint);
    }

    // Shop silhouette
    paint.color = bizColor.withOpacity(isDark ? 0.2 : 0.15);
    paint.style = PaintingStyle.fill;
    final shopRect = RRect.fromRectAndCorners(
      Rect.fromLTWH(30, h * 0.28, w * 0.28, h * 0.58),
      topLeft: const Radius.circular(3),
      topRight: const Radius.circular(3),
    );
    canvas.drawRRect(shopRect, paint);

    // Awning
    paint.color = bizColor;
    canvas.drawRect(Rect.fromLTWH(30, h * 0.2, w * 0.28, h * 0.1), paint);

    // Lit windows
    paint.color = bizColor.withOpacity(0.6 + math.sin(t * math.pi * 2) * 0.15);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(38, h * 0.35, w * 0.06, h * 0.15), const Radius.circular(2)),
      paint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(38 + w * 0.1, h * 0.35, w * 0.06, h * 0.15), const Radius.circular(2)),
      paint,
    );

    // Ground
    paint.color = ext.border1;
    paint.strokeWidth = 1;
    paint.style = PaintingStyle.stroke;
    canvas.drawLine(Offset(0, h * 0.86), Offset(w, h * 0.86), paint);

    // Animated customer dots
    paint.style = PaintingStyle.fill;
    paint.color = ext.upColor.withOpacity(0.7);
    final cx = (t * w * 0.4 + w * 0.55) % (w - 30);
    canvas.drawCircle(Offset(cx, h * 0.8), 3.5, paint);
    canvas.drawCircle(Offset(cx + 18, h * 0.8), 3.5, paint);

    // Neon sign glow
    paint.color = bizColor.withOpacity(0.2 + math.sin(t * math.pi * 4) * 0.1);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.45, h * 0.62, w * 0.45, h * 0.18),
        const Radius.circular(4),
      ),
      paint,
    );
  }

  @override
  bool shouldRepaint(_VizPainter old) =>
      old.t != t || old.isDark != isDark;
}