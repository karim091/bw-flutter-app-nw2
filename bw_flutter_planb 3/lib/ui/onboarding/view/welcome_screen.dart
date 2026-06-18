import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/router/app_router.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ext = BwThemeExtension.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: ext.canvas,
      body: Stack(children: [
        // Grid background
        Positioned.fill(child: CustomPaint(painter: _GridPainter(ext.border1))),
        // Glow orbs (dark only)
        if (isDark) ...[
          Positioned(right: -60, top: -60,
            child: Container(width: 280, height: 280,
              decoration: BoxDecoration(shape: BoxShape.circle,
                color: ext.accent.withOpacity(0.06)))),
          Positioned(left: -40, bottom: -40,
            child: Container(width: 200, height: 200,
              decoration: BoxDecoration(shape: BoxShape.circle,
                color: ext.accentViolet.withOpacity(0.07)))),
        ],
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 52),
                // Logo
                Container(
                  width: 64, height: 64,
                  decoration: BoxDecoration(
                    color: ext.panel, borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: ext.accent.withOpacity(0.3)),
                    boxShadow: [BoxShadow(color: ext.accent.withOpacity(0.18),
                      blurRadius: 20, spreadRadius: 0)],
                  ),
                  child: Center(child: Text('BW',
                    style: AppTextStyles.mono(ext.accent, size: 20)
                      .copyWith(fontWeight: FontWeight.w700))),
                ).animate().fadeIn(duration: 300.ms).scale(begin: const Offset(0.8, 0.8)),
                const SizedBox(height: 20),
                Text('METRO CITY · MENA EDITION',
                  style: AppTextStyles.monoSm(ext.t3))
                  .animate().fadeIn(delay: 100.ms),
                const SizedBox(height: 6),
                Text('BUSINESS\nWORLD',
                  style: AppTextStyles.display1(ext.t1).copyWith(height: 0.9))
                  .animate().fadeIn(delay: 150.ms).slideY(begin: 0.05),
                const SizedBox(height: 14),
                Text(
                  'Run a real business.\nMake real decisions.\nLearn from every consequence.',
                  style: AppTextStyles.body1(ext.t2),
                ).animate().fadeIn(delay: 200.ms),
                const Spacer(),
                _CtaBtn(
                  label: '▶  START YOUR FIRST BUSINESS',
                  primary: true,
                  onTap: () => context.go(AppRoutes.wizard),
                  ext: ext,
                ).animate().fadeIn(delay: 280.ms).slideY(begin: 0.05),
                const SizedBox(height: 10),
                _CtaBtn(
                  label: '◈  CONTINUE LAST SESSION',
                  primary: false,
                  onTap: () => context.go(AppRoutes.home),
                  ext: ext,
                ).animate().fadeIn(delay: 320.ms),
                const SizedBox(height: 28),
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  _Pill('FUN', ext.accent),
                  Padding(padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Text('·', style: TextStyle(color: ext.t3, fontSize: 14))),
                  _Pill('LEARN', ext.accentViolet),
                  Padding(padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Text('·', style: TextStyle(color: ext.t3, fontSize: 14))),
                  _Pill('GROW', ext.upColor),
                ]).animate().fadeIn(delay: 360.ms),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ]),
    );
  }
}

class _CtaBtn extends StatelessWidget {
  final String label; final bool primary;
  final VoidCallback onTap; final BwThemeExtension ext;
  const _CtaBtn({required this.label, required this.primary,
    required this.onTap, required this.ext});
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 15),
      decoration: BoxDecoration(
        color: primary ? ext.accent : ext.accent.withOpacity(0.06),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: ext.accent.withOpacity(primary ? 1.0 : 0.3)),
        boxShadow: primary ? [BoxShadow(color: ext.accent.withOpacity(0.22),
          blurRadius: 22, offset: const Offset(0, 4))] : null,
      ),
      child: Text(label, textAlign: TextAlign.center,
        style: AppTextStyles.ctaLabel(primary ? ext.canvas : ext.accent)),
    ),
  );
}

class _Pill extends StatelessWidget {
  final String text; final Color color;
  const _Pill(this.text, this.color);
  @override
  Widget build(BuildContext context) => Text(text,
    style: TextStyle(fontFamily: 'JetBrainsMono', fontSize: 13,
      fontWeight: FontWeight.w700, color: color, letterSpacing: 1.5));
}

class _GridPainter extends CustomPainter {
  final Color color;
  const _GridPainter(this.color);
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = color..strokeWidth = 0.5;
    for (double x = 0; x < size.width; x += 32)
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), p);
    for (double y = 0; y < size.height; y += 32)
      canvas.drawLine(Offset(0, y), Offset(size.width, y), p);
  }
  @override
  bool shouldRepaint(_GridPainter o) => o.color != color;
}
