import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/router/app_router.dart';
import '../../../domain/entities/business.dart';
import '../viewmodel/onboarding_viewmodel.dart';
import '../../shared/widgets/bw_cta_button.dart';

class WizardScreen extends StatefulWidget {
  const WizardScreen({super.key});
  @override
  State<WizardScreen> createState() => _WizardScreenState();
}

class _WizardScreenState extends State<WizardScreen> {
  final _nameCtrl = TextEditingController();

  @override
  void dispose() { _nameCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<OnboardingViewModel>();
    final ext = BwThemeExtension.of(context);

    return Scaffold(
      backgroundColor: ext.canvas,
      body: Stack(children: [
        Positioned.fill(child: CustomPaint(painter: _GridPainter(ext.border1))),
        SafeArea(
          child: Column(children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(vm.step == WizardStep.pickType ? 'STEP 1 OF 2' : 'STEP 2 OF 2',
                  style: AppTextStyles.monoSm(ext.t3)),
                const SizedBox(height: 4),
                Text(vm.step == WizardStep.pickType
                  ? 'CHOOSE YOUR\nVENTURE'
                  : 'NAME YOUR\nBUSINESS',
                  style: AppTextStyles.display2(ext.t1).copyWith(height: 0.95)),
                const SizedBox(height: 8),
                Text(vm.step == WizardStep.pickType
                  ? 'Each business has a unique risk profile and learning path.'
                  : 'This is your identity in Metro City.',
                  style: AppTextStyles.body2(ext.t2)),
                const SizedBox(height: 12),
                // Progress bar
                Row(children: [
                  Expanded(child: Container(height: 2,
                    decoration: BoxDecoration(
                      color: ext.accent, borderRadius: BorderRadius.circular(2)))),
                  const SizedBox(width: 4),
                  Expanded(child: Container(height: 2,
                    decoration: BoxDecoration(
                      color: vm.step == WizardStep.nameInput ? ext.accent : ext.border1,
                      borderRadius: BorderRadius.circular(2)))),
                ]),
              ]),
            ),
            const SizedBox(height: 12),
            // Body
            Expanded(
              child: vm.step == WizardStep.pickType
                ? _TypePicker(ext: ext)
                : _NameInput(ctrl: _nameCtrl, ext: ext),
            ),
          ]),
        ),
      ]),
    );
  }
}

class _TypePicker extends StatelessWidget {
  final BwThemeExtension ext;
  const _TypePicker({required this.ext});

  static const _types = [
    (BusinessType.coffeeShop,   '☕', Color(0xFFFFAA00)),
    (BusinessType.foodTruck,    '🚚', Color(0xFFFF3D71)),
    (BusinessType.restaurant,   '🍽️', Color(0xFF00E676)),
    (BusinessType.bubbleTea,    '🧋', Color(0xFFD946EF)),
    (BusinessType.sneakerStore, '👟', Color(0xFFF97316)),
    (BusinessType.candyShop,    '🍭', Color(0xFFEC4899)),
  ];

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<OnboardingViewModel>();
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      itemCount: _types.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (_, i) {
        final (type, emoji, color) = _types[i];
        final selected = vm.selectedType == type;
        return _TypeCard(
          emoji: emoji, type: type, color: color,
          selected: selected, ext: ext,
          onTap: () => context.read<OnboardingViewModel>().pickType(type),
        ).animate().fadeIn(delay: (i * 40).ms).slideY(begin: 0.04);
      },
    );
  }
}

class _TypeCard extends StatelessWidget {
  final String emoji; final BusinessType type;
  final Color color; final bool selected;
  final BwThemeExtension ext; final VoidCallback onTap;
  const _TypeCard({required this.emoji, required this.type, required this.color,
    required this.selected, required this.ext, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: selected ? color.withOpacity(0.06) : ext.glass1,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: selected ? color : ext.border1,
          width: selected ? 1.5 : 1),
        boxShadow: selected ? [BoxShadow(color: color.withOpacity(0.12),
          blurRadius: 12)] : null,
      ),
      child: Row(children: [
        Container(width: 44, height: 44, decoration: BoxDecoration(
          color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withOpacity(0.25))),
          child: Center(child: Text(emoji, style: const TextStyle(fontSize: 22)))),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(type.displayName, style: AppTextStyles.label(ext.t1)),
          const SizedBox(height: 3),
          Text('\$${type.startingCapital.toStringAsFixed(0)} starting capital',
            style: AppTextStyles.monoSm(selected ? color : ext.t3)
              .copyWith(letterSpacing: 0.5)),
          const SizedBox(height: 4),
          Text(type.tagline, style: AppTextStyles.body2(ext.t2)
            .copyWith(fontSize: 11), maxLines: 2, overflow: TextOverflow.ellipsis),
        ])),
        if (selected) Icon(Icons.check_circle, color: color, size: 20),
      ]),
    ),
  );
}

class _NameInput extends StatelessWidget {
  final TextEditingController ctrl;
  final BwThemeExtension ext;
  const _NameInput({required this.ctrl, required this.ext});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<OnboardingViewModel>();
    // Pre-fill the field with default name
    if (ctrl.text.isEmpty && vm.businessName.isNotEmpty) {
      ctrl.text = vm.businessName;
      ctrl.selection = TextSelection.fromPosition(
        TextPosition(offset: ctrl.text.length));
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Selected business recap
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: ext.glass1, borderRadius: BorderRadius.circular(10),
            border: Border.all(color: ext.border2)),
          child: Row(children: [
            Text(vm.selectedType?.emoji ?? '☕',
              style: const TextStyle(fontSize: 28)),
            const SizedBox(width: 12),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(vm.selectedType?.displayName ?? '',
                style: AppTextStyles.label(ext.t1)),
              Text('\$${vm.selectedType?.startingCapital.toStringAsFixed(0)} starting capital',
                style: AppTextStyles.monoSm(ext.accent)),
            ]),
          ]),
        ).animate().fadeIn(),
        const SizedBox(height: 20),
        Text('BUSINESS NAME', style: AppTextStyles.monoSm(ext.t3)),
        const SizedBox(height: 8),
        TextField(
          controller: ctrl,
          onChanged: (v) => context.read<OnboardingViewModel>().updateName(v),
          style: AppTextStyles.label(ext.t1).copyWith(fontSize: 16),
          decoration: InputDecoration(
            hintText: 'e.g. Karim\'s Coffee House',
            hintStyle: AppTextStyles.body1(ext.t3),
            suffixIcon: Icon(Icons.edit, color: ext.t3, size: 18),
          ),
          textCapitalization: TextCapitalization.words,
          autofocus: true,
        ).animate().fadeIn(delay: 100.ms),
        const SizedBox(height: 8),
        Text('This is your identity in Metro City. You can change it later.',
          style: AppTextStyles.body2(ext.t3)),
        const Spacer(),
        // Error
        if (vm.errorMessage != null) ...[
          Container(padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: ext.downColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: ext.downColor.withOpacity(0.3))),
            child: Text(vm.errorMessage!,
              style: AppTextStyles.body2(ext.downColor))),
          const SizedBox(height: 12),
        ],
        // Buttons
        Row(children: [
          Expanded(child: OutlinedButton(
            onPressed: () => context.read<OnboardingViewModel>().goBack(),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              side: BorderSide(color: ext.border2),
              foregroundColor: ext.t2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: Text('← BACK', style: AppTextStyles.ctaLabel(ext.t2)),
          )),
          const SizedBox(width: 10),
          Expanded(flex: 2, child: BwCtaButton(
            label: 'SIGN & LAUNCH →',
            isLoading: vm.isLoading,
            onTap: () async {
              await context.read<OnboardingViewModel>().createBusiness();
              if (!context.mounted) return;
              if (vm.status == OnboardingStatus.success) {
                context.go(AppRoutes.ceremony);
              }
            },
          )),
        ]),
        const SizedBox(height: 28),
      ]),
    );
  }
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
