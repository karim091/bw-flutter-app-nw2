import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/router/app_router.dart';
import '../../../domain/entities/supplier.dart';
import '../viewmodel/market_viewmodel.dart';
import '../../shared/widgets/bw_learn_card.dart';

class MarketScreen extends StatelessWidget {
  const MarketScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<MarketViewModel>();
    final ext = BwThemeExtension.of(context);

    return Scaffold(
      backgroundColor: ext.canvas,
      body: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('MARKET', style: AppTextStyles.display2(ext.t1)),
                Text('SUPPLIER CATALOGUE', style: AppTextStyles.monoSm(ext.t3)),
              ]),
              // Search icon
              Container(width: 38, height: 38,
                decoration: BoxDecoration(color: ext.glass2,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: ext.border2)),
                child: Icon(Icons.search, color: ext.t2, size: 18)),
            ]),
          ),
          const SizedBox(height: 10),
          // Category filter
          _FilterBar(ext: ext),
          const SizedBox(height: 6),
          Expanded(child: vm.isLoading
            ? Center(child: CircularProgressIndicator(color: ext.accent))
            : vm.suppliers.isEmpty
              ? _Empty(ext: ext)
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                  itemCount: vm.suppliers.length + 1,
                  itemBuilder: (_, i) {
                    if (i == 0) return BwLearnCard(
                      text: 'Compare suppliers on price, delivery speed, and reliability. Cheapest is not always best — a 3-day delay on milk can cost more than the price difference.',
                    ).animate().fadeIn();
                    final sup = vm.suppliers[i - 1];
                    return _SupplierCard(
                      supplier: sup, ext: ext,
                      onOrder: () {
                        context.read<MarketViewModel>().openCheckout(sup);
                        context.push(AppRoutes.checkout);
                      },
                    ).animate().fadeIn(delay: (i * 50).ms).slideY(begin: 0.04);
                  },
                )),
        ]),
      ),
    );
  }
}

class _FilterBar extends StatefulWidget {
  final BwThemeExtension ext;
  const _FilterBar({required this.ext});
  @override
  State<_FilterBar> createState() => _FilterBarState();
}

class _FilterBarState extends State<_FilterBar> {
  int _sel = 0;
  static const _cats = ['All', 'Coffee Beans', 'Dairy', 'Packaging'];
  @override
  Widget build(BuildContext context) => SizedBox(height: 34,
    child: ListView.builder(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: _cats.length,
      itemBuilder: (_, i) {
        final on = i == _sel;
        return GestureDetector(
          onTap: () => setState(() => _sel = i),
          child: Container(
            margin: const EdgeInsets.only(right: 6),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: on ? widget.ext.accent.withOpacity(0.08) : Colors.transparent,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: on ? widget.ext.accent : widget.ext.border2)),
            child: Text(_cats[i], style: AppTextStyles.monoSm(
              on ? widget.ext.accent : widget.ext.t3).copyWith(letterSpacing: 0.8)),
          ),
        );
      },
    ));
}

class _SupplierCard extends StatelessWidget {
  final Supplier supplier; final BwThemeExtension ext; final VoidCallback onOrder;
  const _SupplierCard({required this.supplier, required this.ext, required this.onOrder});

  Color _hexColor() {
    try {
      return Color(int.parse(supplier.colorHex.replaceFirst('#', '0xFF')));
    } catch (_) { return ext.accent; }
  }

  @override
  Widget build(BuildContext context) {
    final color = _hexColor();
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: ext.glass1, borderRadius: BorderRadius.circular(10),
        border: Border.all(color: ext.border1)),
      child: Column(children: [
        Row(children: [
          // Avatar
          Container(width: 40, height: 40, decoration: BoxDecoration(
            color: color.withOpacity(0.15), shape: BoxShape.circle,
            border: Border.all(color: color.withOpacity(0.3))),
            child: Center(child: Text(supplier.initial,
              style: AppTextStyles.mono(color, size: 13)
                .copyWith(fontWeight: FontWeight.w700)))),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(supplier.name, style: AppTextStyles.label(ext.t1)),
            Text('${supplier.category.toUpperCase()} · ★ ${supplier.rating.toStringAsFixed(1)}',
              style: AppTextStyles.monoSm(ext.t3)),
          ])),
          Text(supplier.deliveryTime,
            style: AppTextStyles.monoSm(ext.t2)),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          _StatCol('PRICE', '\$${supplier.item.price.toStringAsFixed(0)}/${supplier.item.unit}',
            color, ext),
          _StatCol('MIN ORDER', '1 unit', ext.t2, ext),
          _StatCol('INSTALLMENTS',
            supplier.supportsInstallments ? '✓ +${supplier.installmentFeePct.toStringAsFixed(0)}%' : '✗ CASH ONLY',
            supplier.supportsInstallments ? ext.upColor : ext.t3, ext),
          const Spacer(),
          GestureDetector(
            onTap: onOrder,
            child: Container(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: ext.accent, borderRadius: BorderRadius.circular(6)),
              child: Text('ORDER', style: AppTextStyles.ctaLabel(ext.canvas))),
          ),
        ]),
      ]),
    );
  }
}

class _StatCol extends StatelessWidget {
  final String label, value; final Color color; final BwThemeExtension ext;
  const _StatCol(this.label, this.value, this.color, this.ext);
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(right: 16),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: AppTextStyles.monoSm(ext.t3).copyWith(fontSize: 7.5)),
      const SizedBox(height: 2),
      Text(value, style: AppTextStyles.monoSm(color)
        .copyWith(fontWeight: FontWeight.w700, fontSize: 11)),
    ]));
}

class _Empty extends StatelessWidget {
  final BwThemeExtension ext;
  const _Empty({required this.ext});
  @override
  Widget build(BuildContext context) => Center(child: Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Text('◈', style: TextStyle(fontSize: 40, color: ext.t3)),
      const SizedBox(height: 12),
      Text('No suppliers available', style: AppTextStyles.body1(ext.t2)),
    ],
  ));
}
