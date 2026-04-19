import 'package:flutter/material.dart';
import '../core/constants.dart';
import '../models/detection_item.dart';
import '../viewmodels/detection_viewmodel.dart';

// ═══════════════════════════════════════════════════════════════════
// PAGE DÉTECTION
// ═══════════════════════════════════════════════════════════════════
class DetectionPage extends StatefulWidget {
  const DetectionPage({super.key});
  @override
  State<DetectionPage> createState() => _DetectionPageState();
}

class _DetectionPageState extends State<DetectionPage> {
  final _vm = DetectionViewModel();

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

  void _onVmChange() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        backgroundColor: Colors.white, elevation: 0,
        automaticallyImplyLeading: false,
        title: const Text('Détections en temps réel',
            style: TextStyle(fontWeight: FontWeight.bold, color: kText, fontSize: 20)),
        actions: [
          Padding(padding: const EdgeInsets.only(right: 16),
              child: Row(children: [
                Container(width: 8, height: 8,
                    decoration: const BoxDecoration(color: Colors.green, shape: BoxShape.circle)),
                const SizedBox(width: 6),
                const Text('Live', style: TextStyle(color: Colors.green,
                    fontWeight: FontWeight.bold, fontSize: 13)),
              ])),
        ],
        bottom: PreferredSize(preferredSize: const Size.fromHeight(1),
            child: Container(height: 1, color: const Color(0xFFE8ECF4))),
      ),
      body: _vm.loading
          ? const Center(child: CircularProgressIndicator(color: kPrimary))
          : RefreshIndicator(
        onRefresh: _vm.load,
        child: ListView(padding: const EdgeInsets.all(16), children: [
          Container(
            height: 190,
            decoration: BoxDecoration(color: const Color(0xFF1C1C2E),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2),
                  blurRadius: 20, offset: const Offset(0, 8))],
            ),
            child: Stack(children: [
              Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(Icons.videocam, color: Colors.white.withOpacity(0.25), size: 52),
                const SizedBox(height: 8),
                Text('Flux caméra en direct',
                    style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 14)),
              ])),
              Positioned(top: 12, right: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(20)),
                  child: const Row(children: [
                    Icon(Icons.fiber_manual_record, color: Colors.white, size: 10),
                    SizedBox(width: 4),
                    Text('REC', style: TextStyle(color: Colors.white,
                        fontWeight: FontWeight.bold, fontSize: 11)),
                  ]),
                ),
              ),
            ]),
          ),
          const SizedBox(height: 24),
          const Text('Historique des détections',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: kText)),
          const SizedBox(height: 12),
          if (_vm.detections.isEmpty)
            const Center(child: Padding(padding: EdgeInsets.all(30),
                child: Text('Aucune détection pour l\'instant',
                    style: TextStyle(color: kSubText))))
          else
            ..._vm.detections.map((d) => _DetectionCard(detection: d)),
        ]),
      ),
    );
  }
}

class _DetectionCard extends StatelessWidget {
  final DetectionItem detection;
  const _DetectionCard({required this.detection});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white, borderRadius: BorderRadius.circular(16),
        border: Border(left: BorderSide(color: detection.color, width: 4)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05),
            blurRadius: 10, offset: const Offset(0, 3))],
      ),
      child: Row(children: [
        Container(padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: detection.color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(12)),
            child: Icon(detection.icon, color: detection.color, size: 24)),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(detection.objectName, style: const TextStyle(fontWeight: FontWeight.bold,
              fontSize: 15, color: kText)),
          const SizedBox(height: 4),
          Row(children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(color: detection.color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10)),
              child: Text(detection.material, style: TextStyle(color: detection.color,
                  fontWeight: FontWeight.w600, fontSize: 11)),
            ),
            const SizedBox(width: 8),
            Text(detection.timeAgo, style: const TextStyle(color: kSubText, fontSize: 11)),
          ]),
        ])),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text('${detection.confidence}%', style: TextStyle(color: detection.color,
              fontWeight: FontWeight.bold, fontSize: 16)),
          const Text('confiance', style: TextStyle(color: kSubText, fontSize: 10)),
        ]),
      ]),
    );
  }
}
