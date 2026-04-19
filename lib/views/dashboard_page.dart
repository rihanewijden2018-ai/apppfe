import 'package:flutter/material.dart';
import '../core/constants.dart';
import '../core/helpers.dart';
import '../models/material_item.dart';
import '../models/detection_item.dart';
import '../services/supabase_service.dart';
import '../viewmodels/dashboard_viewmodel.dart';

// ═══════════════════════════════════════════════════════════════════
// DASHBOARD
// ═══════════════════════════════════════════════════════════════════
class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});
  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final _vm = DashboardViewModel();

  @override
  void initState() {
    super.initState();
    _vm.addListener(_onVmChange);
    _vm.loadData().then((_) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _checkAlerts());
    });
  }

  @override
  void dispose() {
    _vm.removeListener(_onVmChange);
    _vm.dispose();
    super.dispose();
  }

  void _onVmChange() {
    if (mounted) setState(() {});
  }

  void _checkAlerts() {
    for (final m in _vm.alertMaterials) {
      showSlotNotification(context, m);
    }
  }

  @override
  Widget build(BuildContext context) {
    final total = _vm.materials.fold<int>(0, (s, m) => s + m.count);
    final email = supabase.auth.currentUser?.email ?? '';

    return Scaffold(
      backgroundColor: kBg,
      body: RefreshIndicator(
        onRefresh: _vm.loadData,
        child: CustomScrollView(slivers: [
          SliverAppBar(
            expandedHeight: 160, pinned: true, backgroundColor: kPrimary,
            automaticallyImplyLeading: false,
            actions: [
              Container(
                margin: const EdgeInsets.only(right: 16, top: 8, bottom: 8),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(20)),
                child: Row(children: [
                  Container(width: 8, height: 8,
                      decoration: const BoxDecoration(color: Color(0xFF00FF88), shape: BoxShape.circle)),
                  const SizedBox(width: 6),
                  const Text('En ligne', style: TextStyle(color: Colors.white, fontSize: 12)),
                ]),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              title: Column(mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('Smart Sorter',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                    if (email.isNotEmpty)
                      Text(email, style: const TextStyle(color: Colors.white70, fontSize: 10)),
                  ]),
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(colors: [kPrimary, Color(0xFF0D47A1)],
                      begin: Alignment.topLeft, end: Alignment.bottomRight),
                ),
                child: Align(alignment: Alignment.centerRight,
                    child: Padding(padding: const EdgeInsets.only(right: 20),
                        child: Icon(Icons.recycling, size: 90,
                            color: Colors.white.withOpacity(0.12)))),
              ),
            ),
          ),

          if (_vm.loading)
            const SliverFillRemaining(
                child: Center(child: CircularProgressIndicator(color: kPrimary)))
          else
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverList(delegate: SliverChildListDelegate([
                Row(children: [
                  _QuickStat(label: 'Total aujourd\'hui', value: '$total',
                      icon: Icons.check_circle_outline, color: kAccent),
                  const SizedBox(width: 12),
                  const _QuickStat(label: 'Précision IA', value: '97%',
                      icon: Icons.psychology, color: kPrimary),
                ]),
                const SizedBox(height: 22),
                if (_vm.detections.isNotEmpty) ...[
                  const Text('Dernier objet détecté',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: kText)),
                  const SizedBox(height: 12),
                  _LastDetectedCard(detection: _vm.detections.first),
                  const SizedBox(height: 22),
                ],
                const Text('Niveaux des slots',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: kText)),
                const SizedBox(height: 12),
                ..._vm.materials.map((m) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _MiniSlot(material: m),
                )),
              ])),
            ),
        ]),
      ),
    );
  }
}

class _LastDetectedCard extends StatelessWidget {
  final DetectionItem detection;
  const _LastDetectedCard({required this.detection});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [detection.color, detection.color.withOpacity(0.7)],
            begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: detection.color.withOpacity(0.35),
            blurRadius: 20, offset: const Offset(0, 8))],
      ),
      child: Row(children: [
        Container(padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(color: Colors.white24, shape: BoxShape.circle),
            child: Icon(detection.icon, color: Colors.white, size: 38)),
        const SizedBox(width: 16),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(detection.objectName, style: const TextStyle(color: Colors.white,
              fontWeight: FontWeight.bold, fontSize: 18)),
          const SizedBox(height: 4),
          Text('Matière : ${detection.material}',
              style: const TextStyle(color: Colors.white70, fontSize: 13)),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(20)),
            child: Text('Confiance : ${detection.confidence}%',
                style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
          ),
        ])),
      ]),
    );
  }
}

class _QuickStat extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final Color color;
  const _QuickStat({required this.label, required this.value,
    required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05),
                blurRadius: 10, offset: const Offset(0, 4))]),
        child: Row(children: [
          Container(padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: color, size: 22)),
          const SizedBox(width: 12),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(value, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 20)),
            Text(label, style: const TextStyle(color: kSubText, fontSize: 11)),
          ]),
        ]),
      ),
    );
  }
}

class _MiniSlot extends StatelessWidget {
  final MaterialItem material;
  const _MiniSlot({required this.material});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04),
              blurRadius: 8, offset: const Offset(0, 2))]),
      child: Row(children: [
        Icon(material.icon, color: material.color, size: 20),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text(material.name, style: const TextStyle(fontWeight: FontWeight.w600,
                fontSize: 14, color: kText)),
            Text('${(material.level * 100).toInt()}%',
                style: TextStyle(color: material.color, fontWeight: FontWeight.bold, fontSize: 14)),
          ]),
          const SizedBox(height: 6),
          ClipRRect(borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(value: material.level, minHeight: 6,
                backgroundColor: material.color.withOpacity(0.15),
                valueColor: AlwaysStoppedAnimation<Color>(material.color)),
          ),
        ])),
      ]),
    );
  }
}
