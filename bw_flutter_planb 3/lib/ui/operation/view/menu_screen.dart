import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../shared/widgets/bw_cta_button.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});
  @override State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  final _items = [
    _MenuItem('Espresso',         2.50, 1.10, '☕'),
    _MenuItem('Latte',            4.00, 1.60, '🥛'),
    _MenuItem('Cappuccino',       3.80, 1.40, '☕'),
    _MenuItem('Cold Brew',        4.50, 1.20, '🧊'),
    _MenuItem('Croissant',        2.80, 0.80, '🥐'),
    _MenuItem('Chocolate Cake',   5.00, 1.80, '🍫'),
  ];

  @override
  Widget build(BuildContext context) {
    final ext = BwThemeExtension.of(context);
    return Scaffold(
      backgroundColor: ext.canvas,
      appBar: AppBar(
        title: Text('MENU & PRICING', style: AppTextStyles.monoSm(ext.t2)
          .copyWith(letterSpacing: 1.5)),
        backgroundColor: ext.canvas, foregroundColor: ext.t1, elevation: 0,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addItem(context, ext),
        backgroundColor: ext.accent, foregroundColor: ext.canvas,
        label: Text('+ ADD ITEM', style: AppTextStyles.ctaLabel(ext.canvas)),
      ),
      body: Column(children: [
        // Summary
        Padding(padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
          child: Row(children: [
            _SumCard('AVG MARGIN',
              '${_items.isEmpty ? 0 : (_items.map((i) => i.margin).reduce((a, b) => a + b) / _items.length).toStringAsFixed(0)}%',
              ext.upColor, ext),
            const SizedBox(width: 8),
            _SumCard('ITEMS', '${_items.length}', ext.accent, ext),
            const SizedBox(width: 8),
            _SumCard('AVG PRICE',
              '\$${_items.isEmpty ? 0 : (_items.map((i) => i.price).reduce((a, b) => a + b) / _items.length).toStringAsFixed(2)}',
              ext.accentViolet, ext),
          ])),
        Expanded(child: ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
          itemCount: _items.length,
          itemBuilder: (_, i) => _MenuItemRow(
            item: _items[i], ext: ext,
            onPriceChange: (delta) => setState(() {
              _items[i] = _MenuItem(
                _items[i].name,
                (_items[i].price + delta).clamp(0.5, 99.0),
                _items[i].cost, _items[i].emoji);
            }),
          ),
        )),
      ]),
    );
  }

  void _addItem(BuildContext context, BwThemeExtension ext) {
    showModalBottomSheet(
      context: context, isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: Container(margin: const EdgeInsets.all(12),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: ext.panel, borderRadius: BorderRadius.circular(16),
            border: Border.all(color: ext.border2)),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text('ADD MENU ITEM', style: AppTextStyles.monoSm(ext.t3)),
            const SizedBox(height: 14),
            TextField(decoration: InputDecoration(labelText: 'Item name',
              labelStyle: AppTextStyles.body2(ext.t3)),
              style: AppTextStyles.label(ext.t1)),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(child: TextField(decoration: InputDecoration(labelText: 'Sale price \$',
                labelStyle: AppTextStyles.body2(ext.t3)),
                style: AppTextStyles.label(ext.t1), keyboardType: TextInputType.number)),
              const SizedBox(width: 10),
              Expanded(child: TextField(decoration: InputDecoration(labelText: 'Cost \$',
                labelStyle: AppTextStyles.body2(ext.t3)),
                style: AppTextStyles.label(ext.t1), keyboardType: TextInputType.number)),
            ]),
            const SizedBox(height: 16),
            BwCtaButton(label: 'ADD TO MENU', onTap: () => Navigator.pop(ctx)),
          ])),
      ),
    );
  }
}

class _MenuItem {
  final String name, emoji;
  final double price, cost;
  _MenuItem(this.name, this.price, this.cost, this.emoji);
  double get margin => ((price - cost) / price * 100);
}

class _MenuItemRow extends StatelessWidget {
  final _MenuItem item; final BwThemeExtension ext;
  final ValueChanged<double> onPriceChange;
  const _MenuItemRow({required this.item, required this.ext, required this.onPriceChange});

  @override
  Widget build(BuildContext context) {
    final marginColor = item.margin > 60 ? ext.upColor
      : item.margin > 40 ? ext.accentAmber : ext.downColor;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(color: ext.glass1, borderRadius: BorderRadius.circular(10),
        border: Border.all(color: ext.border1)),
      child: Row(children: [
        Text(item.emoji, style: const TextStyle(fontSize: 22)),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(item.name, style: AppTextStyles.label(ext.t1)),
          Row(children: [
            Text('Cost: \$${item.cost.toStringAsFixed(2)}',
              style: AppTextStyles.monoSm(ext.t3)),
            const SizedBox(width: 10),
            Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(color: marginColor.withOpacity(0.12),
                borderRadius: BorderRadius.circular(4)),
              child: Text('${item.margin.toStringAsFixed(0)}% margin',
                style: AppTextStyles.monoSm(marginColor)
                  .copyWith(fontWeight: FontWeight.w700))),
          ]),
        ])),
        // Price stepper
        Row(children: [
          _MiniBtn('−', () => onPriceChange(-0.25), ext),
          Padding(padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Text('\$${item.price.toStringAsFixed(2)}',
              style: AppTextStyles.monoMd(ext.accent)
                .copyWith(fontWeight: FontWeight.w700))),
          _MiniBtn('+', () => onPriceChange(0.25), ext),
        ]),
      ]),
    );
  }
}

class _MiniBtn extends StatelessWidget {
  final String label; final VoidCallback onTap; final BwThemeExtension ext;
  const _MiniBtn(this.label, this.onTap, this.ext);
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(width: 28, height: 28, decoration: BoxDecoration(
      color: ext.glass2, borderRadius: BorderRadius.circular(6),
      border: Border.all(color: ext.border2)),
      child: Center(child: Text(label, style: AppTextStyles.monoMd(
        label == '+' ? ext.accent : ext.t2).copyWith(fontSize: 16)))));
}

class _SumCard extends StatelessWidget {
  final String label, value; final Color color; final BwThemeExtension ext;
  const _SumCard(this.label, this.value, this.color, this.ext);
  @override
  Widget build(BuildContext context) => Expanded(child: Container(
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(color: ext.glass1, borderRadius: BorderRadius.circular(8),
      border: Border.all(color: ext.border1)),
    child: Column(children: [
      Text(label, style: AppTextStyles.monoSm(ext.t3).copyWith(fontSize: 8)),
      const SizedBox(height: 4),
      Text(value, style: AppTextStyles.monoMd(color)
        .copyWith(fontWeight: FontWeight.w700, fontSize: 15)),
    ])));
}
