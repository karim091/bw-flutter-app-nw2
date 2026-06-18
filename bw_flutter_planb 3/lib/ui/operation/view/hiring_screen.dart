import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../shared/widgets/bw_cta_button.dart';

class HiringScreen extends StatefulWidget {
  const HiringScreen({super.key});
  @override State<HiringScreen> createState() => _HiringScreenState();
}

class _HiringScreenState extends State<HiringScreen> {
  int _tab = 0; // 0=team, 1=candidates

  final _team = [
    _Staff('R', 'Rami Al-Hassan', 'Head Barista', 220, 4.8, 'Active',
      [85, 92, 78], const Color(0xFF4488FF)),
    _Staff('D', 'Dina Nasser', 'Cashier', 120, 4.2, 'Raise Due',
      [72, 68, 45], const Color(0xFF00E676)),
  ];
  final _candidates = [
    _Staff('H', 'Hassan Karimi', 'Barista Trainee', 95, 3.8, 'Available',
      [65, 72, 88], const Color(0xFFFFAA00)),
    _Staff('L', 'Lina Sharif', 'Cashier', 100, 4.1, 'Available',
      [78, 70, 82], const Color(0xFF9B6DFF)),
  ];

  @override
  Widget build(BuildContext context) {
    final ext = BwThemeExtension.of(context);
    return Scaffold(
      backgroundColor: ext.canvas,
      appBar: AppBar(
        title: Text('HIRING & TEAM', style: AppTextStyles.monoSm(ext.t2)
          .copyWith(letterSpacing: 1.5)),
        backgroundColor: ext.canvas, foregroundColor: ext.t1, elevation: 0,
        actions: [
          Padding(padding: const EdgeInsets.only(right: 16),
            child: Center(child: Text('\$340/WK', style: AppTextStyles.monoSm(ext.downColor)
              .copyWith(fontWeight: FontWeight.w700)))),
        ],
      ),
      body: Column(children: [
        // Tab bar
        Padding(padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(children: [
            _TabBtn('Your Team (${_team.length})', _tab == 0, ext,
              () => setState(() => _tab = 0)),
            const SizedBox(width: 8),
            _TabBtn('Candidates (${_candidates.length})', _tab == 1, ext,
              () => setState(() => _tab = 1)),
          ])),
        const SizedBox(height: 10),
        Expanded(child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
          children: (_tab == 0 ? _team : _candidates)
            .map((s) => _StaffCard(staff: s, ext: ext, isCandidate: _tab == 1))
            .toList(),
        )),
      ]),
    );
  }
}

class _Staff {
  final String init, name, role, status;
  final double wage, rating;
  final List<int> skills; // speed, quality, morale
  final Color color;
  const _Staff(this.init, this.name, this.role, this.wage, this.rating,
    this.status, this.skills, this.color);
}

class _TabBtn extends StatelessWidget {
  final String label; final bool selected; final BwThemeExtension ext;
  final VoidCallback onTap;
  const _TabBtn(this.label, this.selected, this.ext, this.onTap);
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: selected ? ext.accent.withOpacity(0.08) : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: selected ? ext.accent : ext.border2)),
      child: Text(label, style: AppTextStyles.monoSm(selected ? ext.accent : ext.t2))));
}

class _StaffCard extends StatelessWidget {
  final _Staff staff; final BwThemeExtension ext; final bool isCandidate;
  const _StaffCard({required this.staff, required this.ext, required this.isCandidate});

  Color get _statusColor {
    if (staff.status == 'Active') return ext.upColor;
    if (staff.status == 'Raise Due') return ext.accentAmber;
    return ext.accent;
  }
  @override
  Widget build(BuildContext context) {
    final metrics = [
      ('SPEED',   staff.skills[0], ext.accent),
      ('QUALITY', staff.skills[1], const Color(0xFF00D4FF)),
      ('MORALE',  staff.skills[2], staff.skills[2] < 50 ? ext.downColor : ext.accentViolet),
    ];
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: ext.glass1, borderRadius: BorderRadius.circular(10),
        border: Border.all(color: ext.border2)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(width: 40, height: 40, decoration: BoxDecoration(
            color: staff.color.withOpacity(0.15), shape: BoxShape.circle,
            border: Border.all(color: staff.color.withOpacity(0.4))),
            child: Center(child: Text(staff.init,
              style: AppTextStyles.monoLg(staff.color).copyWith(fontWeight: FontWeight.w700)))),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(staff.name, style: AppTextStyles.label(ext.t1)),
            Text('${staff.role.toUpperCase()} · \$${staff.wage.toStringAsFixed(0)}/WK',
              style: AppTextStyles.monoSm(ext.t3)),
          ])),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text('★ ${staff.rating.toStringAsFixed(1)}',
              style: AppTextStyles.monoSm(const Color(0xFFFFAA00))
                .copyWith(fontWeight: FontWeight.w700)),
            Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(color: _statusColor.withOpacity(0.12),
                borderRadius: BorderRadius.circular(4)),
              child: Text(staff.status.toUpperCase(),
                style: AppTextStyles.monoSm(_statusColor).copyWith(fontSize: 8))),
          ]),
        ]),
        const SizedBox(height: 12),
        // Skill bars
        ...metrics.map((m) {
          final (lbl, val, color) = m;
          return Padding(padding: const EdgeInsets.only(bottom: 6),
            child: Row(children: [
              SizedBox(width: 52, child: Text(lbl, style: AppTextStyles.monoSm(ext.t3))),
              const SizedBox(width: 8),
              Expanded(child: ClipRRect(borderRadius: BorderRadius.circular(2),
                child: LinearProgressIndicator(value: val / 100, minHeight: 3,
                  backgroundColor: ext.border1,
                  valueColor: AlwaysStoppedAnimation(color)))),
              const SizedBox(width: 8),
              SizedBox(width: 28, child: Text('$val',
                style: AppTextStyles.monoSm(color), textAlign: TextAlign.right)),
            ]));
        }),
        if (isCandidate) ...[
          const SizedBox(height: 12),
          BwCtaButton(
            label: 'HIRE ${staff.name.split(' ')[0].toUpperCase()} — \$${staff.wage.toStringAsFixed(0)}/WK',
            onTap: () => _confirmHire(context),
          ),
        ] else if (staff.status == 'Raise Due') ...[
          const SizedBox(height: 10),
          BwCtaButton(
            label: 'GIVE RAISE — RETAIN ${staff.name.split(' ')[0].toUpperCase()}',
            style: BwButtonStyle.ghost,
            onTap: () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Text('Raise given — morale +15',
                style: AppTextStyles.body2(Colors.white)))),
          ),
        ],
      ]),
    );
  }

  void _confirmHire(BuildContext context) => showDialog(
    context: context,
    builder: (ctx) {
      final ext = BwThemeExtension.of(ctx);
      return AlertDialog(
        backgroundColor: ext.panel,
        title: Text('Hire ${staff.name}?', style: AppTextStyles.label(ext.t1)),
        content: Text(
          'This adds \$${staff.wage.toStringAsFixed(0)}/week to your fixed costs.\n'
          'Make sure your revenue can cover it.',
          style: AppTextStyles.body2(ext.t2)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx),
            child: Text('CANCEL', style: AppTextStyles.ctaLabel(ext.t2))),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text('${staff.name} hired!',
                  style: AppTextStyles.body2(Colors.white)),
                backgroundColor: ext.upColor));
            },
            child: Text('CONFIRM HIRE', style: AppTextStyles.ctaLabel(ext.accent))),
        ],
      );
    },
  );
}
