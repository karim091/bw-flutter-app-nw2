import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/router/app_router.dart';
import '../viewmodel/onboarding_viewmodel.dart';
import '../../shared/widgets/bw_cta_button.dart';

class CeremonyScreen extends StatefulWidget {
  const CeremonyScreen({super.key});
  @override
  State<CeremonyScreen> createState() => _CeremonyScreenState();
}

class _CeremonyScreenState extends State<CeremonyScreen> {
  bool _allDone = false;

  @override
  void initState() {
    super.initState();
    // Simulate ceremony completing after items animate in
    Future.delayed(const Duration(milliseconds: 2800), () {
      if (mounted) setState(() => _allDone = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final ext = BwThemeExtension.of(context);
    final vm = context.watch<OnboardingViewModel>();
    final biz = vm.createdBusiness;
    final bizName = biz?.name ?? 'Your Business';
    final capital = biz?.cash ?? 10000;

    final items = [
      (ext.upColor,    'Lease signed — Prime City Center'),
      (ext.upColor,    'Starter staff hired'),
      (ext.upColor,    'Equipment delivered'),
      (ext.upColor,    'Food vendor permit activated'),
      (ext.upColor,    'Starter stock delivered'),
      (ext.accent,     'Doors open — first event is waiting...'),
    ];

    return Scaffold(
      backgroundColor: ext.canvas,
      body: Stack(children: [
        Positioned.fill(child: CustomPaint(painter: _GridPainter(ext.border1))),
        // Glow
        Positioned(right: -80, top: -80,
          child: Container(width: 300, height: 300,
            decoration: BoxDecoration(shape: BoxShape.circle,
              color: ext.accent.withOpacity(0.05)))),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(children: [
              const SizedBox(height: 20),
              Text('METRO CITY · SECTOR 4B', style: AppTextStyles.monoSm(ext.t3)),
              const SizedBox(height: 8),
              Text('BUILDING\nYOUR BUSINESS', style: AppTextStyles.display2(ext.t1)
                .copyWith(height: 0.95), textAlign: TextAlign.center)
                .animate().fadeIn(),
              const SizedBox(height: 6),
              Text('$bizName is coming online...',
                style: AppTextStyles.body2(ext.t2), textAlign: TextAlign.center),
              const SizedBox(height: 20),
              // Overall progress bar
              ClipRRect(borderRadius: BorderRadius.circular(2),
                child: LinearProgressIndicator(
                  value: _allDone ? 1.0 : 0.88,
                  backgroundColor: ext.border1,
                  valueColor: AlwaysStoppedAnimation(ext.accentViolet),
                  minHeight: 3,
                )).animate().fadeIn(delay: 200.ms),
              const SizedBox(height: 20),
              // Ceremony checklist card
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: ext.glass1, borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: ext.border2)),
                child: Column(children: items.asMap().entries.map((e) {
                  final i = e.key; final (color, text) = e.value;
                  return _CeremonyItem(
                    color: color, text: text,
                    delay: Duration(milliseconds: 300 + i * 350),
                  );
                }).toList()),
              ).animate().fadeIn(delay: 100.ms),
              const SizedBox(height: 20),
              // Stats row
              Row(children: [
                _StatChip(label: 'CASH', value: '\$${capital.toStringAsFixed(0)}',
                  color: ext.accent, ext: ext),
                const SizedBox(width: 8),
                _StatChip(label: 'REPUTATION', value: '40',
                  color: ext.accentViolet, ext: ext),
                const SizedBox(width: 8),
                _StatChip(label: 'DAY', value: '1',
                  color: ext.upColor, ext: ext),
              ]).animate().fadeIn(delay: 600.ms),
              const Spacer(),
              AnimatedOpacity(
                opacity: _allDone ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 500),
                child: BwCtaButton(
                  label: '▶  ENTER ${bizName.toUpperCase()}',
                  onTap: () {
                    context.read<OnboardingViewModel>().reset();
                    context.go(AppRoutes.home);
                  },
                ),
              ),
              const SizedBox(height: 28),
            ]),
          ),
        ),
      ]),
    );
  }
}

class _CeremonyItem extends StatelessWidget {
  final Color color; final String text; final Duration delay;
  const _CeremonyItem({required this.color, required this.text, required this.delay});
  @override
  Widget build(BuildContext context) {
    final ext = BwThemeExtension.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(
          color: color, shape: BoxShape.circle,
          boxShadow: [BoxShadow(color: color.withOpacity(0.5), blurRadius: 6)])),
        const SizedBox(width: 14),
        Text(text, style: AppTextStyles.body2(ext.t1).copyWith(fontWeight: FontWeight.w500)),
      ]),
    ).animate().fadeIn(delay: delay).slideX(begin: -0.05);
  }
}

class _StatChip extends StatelessWidget {
  final String label, value; final Color color; final BwThemeExtension ext;
  const _StatChip({required this.label, required this.value,
    required this.color, required this.ext});
  @override
  Widget build(BuildContext context) => Expanded(child: Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(color: ext.glass1, borderRadius: BorderRadius.circular(8),
      border: Border.all(color: ext.border1)),
    child: Column(children: [
      Text(label, style: AppTextStyles.monoSm(ext.t3)),
      const SizedBox(height: 4),
      Text(value, style: AppTextStyles.monoHero(color)),
    ]),
  ));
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
