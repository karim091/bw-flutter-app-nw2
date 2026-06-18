import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_text_styles.dart';
import '../viewmodel/market_viewmodel.dart';
import '../../shared/widgets/bw_cta_button.dart';
import '../../shared/widgets/bw_learn_card.dart';
import '../../home/viewmodel/home_viewmodel.dart';

class CheckoutScreen extends StatelessWidget {
  const CheckoutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<MarketViewModel>();
    final ext = BwThemeExtension.of(context);
    final ck = vm.checkout;
    final sup = ck.supplier;

    if (sup == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => context.pop());
      return const SizedBox.shrink();
    }

    Color supColor;
    try {
      supColor = Color(int.parse(sup.colorHex.replaceFirst('#', '0xFF')));
    } catch (_) { supColor = ext.accent; }

    return Scaffold(
      backgroundColor: ext.canvas,
      appBar: AppBar(
        title: Text('PURCHASE ORDER', style: AppTextStyles.monoSm(ext.t2)
          .copyWith(letterSpacing: 1.5)),
        backgroundColor: ext.canvas, foregroundColor: ext.t1, elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Learn card
          BwLearnCard(text: 'CASH vs INSTALLMENTS: Paying in full is cheaper. Installments cost ${sup.installmentFeePct.toStringAsFixed(0)}% extra but protect your cash flow today. Know the real cost of each.'),
          // Supplier mini card
          Container(padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: ext.glass1, borderRadius: BorderRadius.circular(10),
              border: Border.all(color: ext.border2)),
            child: Row(children: [
              Container(width: 36, height: 36, decoration: BoxDecoration(
                color: supColor.withOpacity(0.15), shape: BoxShape.circle,
                border: Border.all(color: supColor.withOpacity(0.3))),
                child: Center(child: Text(sup.initial,
                  style: AppTextStyles.mono(supColor, size: 11)
                    .copyWith(fontWeight: FontWeight.w700)))),
              const SizedBox(width: 10),
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(sup.name, style: AppTextStyles.label(ext.t1)),
                Text('★ ${sup.rating.toStringAsFixed(1)} · ${sup.deliveryTime} delivery',
                  style: AppTextStyles.monoSm(ext.t3)),
              ]),
            ])),
          const SizedBox(height: 14),
          // Item + qty
          Container(padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: ext.glass1, borderRadius: BorderRadius.circular(10),
              border: Border.all(color: ext.border2)),
            child: Row(children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(sup.item.name, style: AppTextStyles.label(ext.t1)),
                Text('\$${sup.item.price.toStringAsFixed(2)} each',
                  style: AppTextStyles.monoSm(ext.accent)),
              ])),
              // Stepper
              Container(decoration: BoxDecoration(color: ext.glass2,
                borderRadius: BorderRadius.circular(8), border: Border.all(color: ext.border2)),
                child: Row(children: [
                  _StepBtn('-', () => vm.updateQuantity(-1), ext),
                  Padding(padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text('${ck.quantity}', style: AppTextStyles.monoHero(ext.t1)
                      .copyWith(fontSize: 18))),
                  _StepBtn('+', () => vm.updateQuantity(1), ext),
                ])),
            ])),
          const SizedBox(height: 14),
          // Delivery speed
          _SectionLabel('DELIVERY SPEED', ext),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(child: _ToggleBtn(
              label: 'STANDARD', sub: '1–2 days · FREE',
              selected: ck.deliverySpeed == DeliverySpeed.standard,
              color: ext.accent, ext: ext,
              onTap: () => vm.setDeliverySpeed(DeliverySpeed.standard))),
            const SizedBox(width: 8),
            Expanded(child: _ToggleBtn(
              label: '⚡ INSTANT', sub: '2 hours · +15%',
              selected: ck.deliverySpeed == DeliverySpeed.instant,
              color: ext.accentAmber, ext: ext,
              onTap: () => vm.setDeliverySpeed(DeliverySpeed.instant))),
          ]),
          const SizedBox(height: 14),
          // Payment mode
          _SectionLabel('PAYMENT MODE', ext),
          const SizedBox(height: 8),
          if (sup.supportsInstallments)
            Row(children: [
              Expanded(child: _ToggleBtn(
                label: '💵 CASH', sub: 'Pay in full now',
                selected: ck.paymentMode == PaymentMode.cash,
                color: ext.accent, ext: ext,
                onTap: () => vm.setPaymentMode(PaymentMode.cash))),
              const SizedBox(width: 8),
              Expanded(child: _ToggleBtn(
                label: '📅 INSTALLMENTS', sub: '+${sup.installmentFeePct.toStringAsFixed(0)}% fee · 30% down',
                selected: ck.paymentMode == PaymentMode.installment,
                color: ext.accentViolet, ext: ext,
                onTap: () => vm.setPaymentMode(PaymentMode.installment))),
            ])
          else
            Container(padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: ext.glass1, borderRadius: BorderRadius.circular(8),
                border: Border.all(color: ext.border1)),
              child: Text('💵  Cash only — this supplier does not offer installments.',
                style: AppTextStyles.body2(ext.t2))),
          const SizedBox(height: 16),
          // Totals
          Container(padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: ext.glass1, borderRadius: BorderRadius.circular(10),
              border: Border.all(color: ext.border2)),
            child: Column(children: [
              _TotalRow('Goods (${ck.quantity}×)',
                '\$${ck.goodsTotal.toStringAsFixed(2)}', ext.t1, ext),
              _TotalRow('Delivery fee',
                ck.deliveryFee == 0 ? 'FREE' : '\$${ck.deliveryFee.toStringAsFixed(2)}',
                ck.deliveryFee == 0 ? ext.upColor : ext.t1, ext),
              if (ck.installmentFee > 0)
                _TotalRow('Installment fee (+${sup.installmentFeePct.toStringAsFixed(0)}%)',
                  '\$${ck.installmentFee.toStringAsFixed(2)}', ext.accentAmber, ext),
              Divider(color: ext.border2, height: 20),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text(ck.paymentMode == PaymentMode.installment
                  ? 'Due now (30%)' : 'Total due now',
                  style: AppTextStyles.label(ext.t1)),
                Text('\$${ck.cashNow.toStringAsFixed(2)}',
                  style: AppTextStyles.monoHero(ext.accent).copyWith(fontSize: 20)),
              ]),
              if (ck.paymentMode == PaymentMode.installment) ...[
                const SizedBox(height: 4),
                Text('Remaining \$${(ck.grandTotal - ck.cashNow).toStringAsFixed(2)} in monthly payments',
                  style: AppTextStyles.monoSm(ext.t3)),
              ],
            ])),
          const SizedBox(height: 16),
          BwCtaButton(
            label: 'CONFIRM — PAY \$${ck.cashNow.toStringAsFixed(2)}',
            onTap: () async {
              final ok = await context.read<MarketViewModel>().confirmPurchase();
              if (!context.mounted) return;
              if (ok) {
                context.read<HomeViewModel>().refresh();
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text('✓ Order placed!',
                    style: AppTextStyles.body2(ext.canvas)),
                  backgroundColor: ext.upColor));
                context.pop();
              } else {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text('⚠ Not enough cash',
                    style: AppTextStyles.body2(Colors.white)),
                  backgroundColor: ext.downColor));
              }
            },
          ),
        ]),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text; final BwThemeExtension ext;
  const _SectionLabel(this.text, this.ext);
  @override
  Widget build(BuildContext context) => Text(text, style: AppTextStyles.monoSm(ext.t3));
}

class _StepBtn extends StatelessWidget {
  final String label; final VoidCallback onTap; final BwThemeExtension ext;
  const _StepBtn(this.label, this.onTap, this.ext);
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Padding(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Text(label, style: AppTextStyles.monoLg(
        label == '+' ? ext.accent : ext.t2).copyWith(fontSize: 18))));
}

class _ToggleBtn extends StatelessWidget {
  final String label, sub; final bool selected;
  final Color color; final BwThemeExtension ext; final VoidCallback onTap;
  const _ToggleBtn({required this.label, required this.sub,
    required this.selected, required this.color, required this.ext, required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: AnimatedContainer(duration: const Duration(milliseconds: 150),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: selected ? color.withOpacity(0.08) : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: selected ? color : ext.border1)),
      child: Column(children: [
        Text(label, style: AppTextStyles.monoSm(selected ? color : ext.t2)
          .copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 2),
        Text(sub, style: AppTextStyles.monoSm(ext.t3).copyWith(fontSize: 8.5)),
      ])));
}

class _TotalRow extends StatelessWidget {
  final String label, value; final Color color; final BwThemeExtension ext;
  const _TotalRow(this.label, this.value, this.color, this.ext);
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(label, style: AppTextStyles.body2(ext.t2)),
      Text(value, style: AppTextStyles.monoMd(color).copyWith(fontWeight: FontWeight.w700)),
    ]));
}
