import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../core/constants.dart';
import '../core/helpers.dart';
import '../models/material_item.dart';
import '../viewmodels/statistics_viewmodel.dart';

class StatisticsPage extends StatefulWidget {
  const StatisticsPage({super.key});
  @override
  State<StatisticsPage> createState() => _StatisticsPageState();
}

class _StatisticsPageState extends State<StatisticsPage> {
  final _vm = StatisticsViewModel();

  @override
  void initState() {
    super.initState();
    _vm.addListener(_onVmChange);
    _vm.load();
  }

  @override
  void dispose() {
    _vm.removeListener(_onVmChange);
    _vm.dispose();
    super.dispose();
  }

  void _onVmChange() { if (mounted) setState(() {}); }

  @override
  Widget build(BuildContext context) {
    final total = _vm.materials.fold<int>(0, (s, m) => s + m.count);
    return Scaffold(
      backgroundColor: kBg,
      appBar: buildAppBar('Statistiques du jour'),
      body: _vm.loading
          ? const Center(child: CircularProgressIndicator(color: kPrimary))
          : RefreshIndicator(
        onRefresh: _vm.load,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _buildSummaryBanner(total),
            const SizedBox(height: 24),
            const Text('Répartition par matière',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: kText)),
            const SizedBox(height: 16),
            _buildDonutSection(total),
            const SizedBox(height: 24),
            const Text('Détail par matière',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: kText)),
            const SizedBox(height: 12),
            _buildDetailSection(total),
            const SizedBox(height: 20),
          ]),
        ),
      ),
    );
  }

  Widget _buildSummaryBanner(int total) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [kPrimary, Color(0xFF0D47A1)],
            begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: kPrimary.withOpacity(0.3),
            blurRadius: 20, offset: const Offset(0, 8))],
      ),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
        _SummaryItem(label: 'Total triés', value: '$total', icon: Icons.recycling),
        Container(width: 1, height: 50, color: Colors.white30),
        const _SummaryItem(label: 'Précision', value: '97%', icon: Icons.psychology),
        Container(width: 1, height: 50, color: Colors.white30),
        _SummaryItem(label: 'Alertes',
          value: '${_vm.materials.where((m) => m.level >= 0.85).length}',
          icon: Icons.warning_amber),
      ]),
    );
  }

  Widget _buildDonutSection(int total) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05),
              blurRadius: 15, offset: const Offset(0, 5))]),
      child: Column(children: [
        SizedBox(height: 250, child: Stack(alignment: Alignment.center, children: [
          CustomPaint(size: const Size(220, 220),
              painter: _DonutChartPainter(materials: _vm.materials, total: total)),
          Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Icon(Icons.recycling, color: kPrimary, size: 28),
            const SizedBox(height: 4),
            Text('$total', style: const TextStyle(color: kText,
                fontWeight: FontWeight.bold, fontSize: 28)),
            const Text('objets triés', style: TextStyle(color: kSubText, fontSize: 12)),
          ]),
        ])),
        const SizedBox(height: 20),
        Wrap(spacing: 12, runSpacing: 10,
          children: _vm.materials.map((m) {
            final pct = total > 0 ? (m.count / total * 100).toInt() : 0;
            return Row(mainAxisSize: MainAxisSize.min, children: [
              Container(width: 12, height: 12,
                  decoration: BoxDecoration(color: m.color, shape: BoxShape.circle)),
              const SizedBox(width: 5),
              Text('${m.name} ($pct%)', style: const TextStyle(fontSize: 11, color: kText)),
            ]);
          }).toList()),
      ]),
    );
  }

  Widget _buildDetailSection(int total) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05),
              blurRadius: 15, offset: const Offset(0, 5))]),
      child: Column(children: _vm.materials.map((m) {
        final pct = total > 0 ? m.count / total : 0.0;
        return Padding(padding: const EdgeInsets.only(bottom: 16), child: Column(children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Row(children: [
              Icon(m.icon, color: m.color, size: 16), const SizedBox(width: 8),
              Text(m.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: kText)),
            ]),
            Text('${m.count} (${(pct * 100).toInt()}%)',
                style: TextStyle(color: m.color, fontWeight: FontWeight.bold, fontSize: 12)),
          ]),
          const SizedBox(height: 6),
          ClipRRect(borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(value: pct, minHeight: 10,
                backgroundColor: m.color.withOpacity(0.12),
                valueColor: AlwaysStoppedAnimation<Color>(m.color))),
        ]));
      }).toList()),
    );
  }
}

class _DonutChartPainter extends CustomPainter {
  final List<MaterialItem> materials;
  final int total;
  _DonutChartPainter({required this.materials, required this.total});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    const strokeWidth = 36.0;
    const gapAngle = 0.03;
    final rect = Rect.fromCircle(center: center, radius: radius - strokeWidth / 2);
    double startAngle = -math.pi / 2;
    for (final m in materials) {
      if (total == 0) break;
      final sweep = (m.count / total) * (2 * math.pi) - gapAngle;
      if (sweep <= 0) continue;
      final paint = Paint()..color = m.color..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth..strokeCap = StrokeCap.round;
      canvas.drawArc(rect, startAngle, sweep, false, paint);
      startAngle += sweep + gapAngle;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _SummaryItem extends StatelessWidget {
  final String label, value;
  final IconData icon;
  const _SummaryItem({required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Icon(icon, color: Colors.white70, size: 22),
      const SizedBox(height: 6),
      Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 22)),
      Text(label, style: const TextStyle(color: Colors.white70, fontSize: 11)),
    ]);
  }
}
