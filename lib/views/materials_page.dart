import 'package:flutter/material.dart';
import '../core/constants.dart';
import '../core/helpers.dart';
import '../models/material_item.dart';
import '../viewmodels/materials_viewmodel.dart';

// ═══════════════════════════════════════════════════════════════════
// PAGE MATÉRIAUX
// ═══════════════════════════════════════════════════════════════════
class MaterialsPage extends StatefulWidget {
  const MaterialsPage({super.key});
  @override
  State<MaterialsPage> createState() => _MaterialsPageState();
}

class _MaterialsPageState extends State<MaterialsPage> {
  final _vm = MaterialsViewModel();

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

  Future<void> _resetSlot(MaterialItem material) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(children: [
          Icon(Icons.refresh, color: material.color),
          const SizedBox(width: 10),
          const Text('Reset du slot'),
        ]),
        content: Text(
            'Confirmer le reset du slot "${material.name}" ?\n\nLe niveau sera remis à 0%.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false),
              child: const Text('Annuler', style: TextStyle(color: Colors.grey))),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
                backgroundColor: material.color, foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            child: const Text('Confirmer'),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    final success = await _vm.resetSlot(material);
    if (!mounted) return;
    if (success) {
      _showSnack('Slot "${material.name}" remis à 0% ✅', Colors.green);
    } else {
      _showSnack('Erreur lors du reset', Colors.red);
    }
  }

  void _showSnack(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: color,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.all(12),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      appBar: buildAppBar('Matériaux & Slots'),
      body: _vm.loading
          ? const Center(child: CircularProgressIndicator(color: kPrimary))
          : RefreshIndicator(
        onRefresh: _vm.load,
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: _vm.materials.length,
          itemBuilder: (_, i) => _MaterialCard(
            material: _vm.materials[i],
            onReset: () => _resetSlot(_vm.materials[i]),
          ),
        ),
      ),
    );
  }
}

class _MaterialCard extends StatelessWidget {
  final MaterialItem material;
  final VoidCallback onReset;
  const _MaterialCard({required this.material, required this.onReset});

  Color get _alertColor {
    if (material.level >= 1.0)  return Colors.red;
    if (material.level >= 0.85) return Colors.red;
    if (material.level >= 0.60) return Colors.orange;
    return Colors.green;
  }

  String get _alertText {
    if (material.level >= 1.0)  return '🚨 SLOT PLEIN !';
    if (material.level >= 0.85) return '⚠ Presque plein !';
    if (material.level >= 0.60) return 'Niveau moyen';
    return '✓ Niveau bas';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06),
              blurRadius: 15, offset: const Offset(0, 5))]),
      child: Column(children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [material.color, material.color.withOpacity(0.75)],
                begin: Alignment.topLeft, end: Alignment.bottomRight),
            borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20), topRight: Radius.circular(20)),
          ),
          child: Row(children: [
            Container(padding: const EdgeInsets.all(12),
                decoration: const BoxDecoration(color: Colors.white24, shape: BoxShape.circle),
                child: Icon(material.icon, color: Colors.white, size: 28)),
            const SizedBox(width: 14),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(material.name, style: const TextStyle(color: Colors.white,
                  fontWeight: FontWeight.bold, fontSize: 19)),
              Text('${material.count} objets collectés',
                  style: const TextStyle(color: Colors.white70, fontSize: 13)),
            ])),
            Stack(alignment: Alignment.center, children: [
              SizedBox(width: 58, height: 58,
                child: CircularProgressIndicator(
                    value: material.level.clamp(0.0, 1.0), strokeWidth: 5,
                    backgroundColor: Colors.white30,
                    valueColor: const AlwaysStoppedAnimation<Color>(Colors.white)),
              ),
              Text('${(material.level * 100).toInt()}%',
                  style: const TextStyle(color: Colors.white,
                      fontWeight: FontWeight.bold, fontSize: 13)),
            ]),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.all(18),
          child: Column(children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text('Capacité du slot', style: TextStyle(color: kSubText, fontSize: 13)),
              Text('${material.count}/20 items',
                  style: const TextStyle(color: kText, fontWeight: FontWeight.w600, fontSize: 13)),
            ]),
            const SizedBox(height: 10),
            ClipRRect(borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                  value: material.level.clamp(0.0, 1.0), minHeight: 12,
                  backgroundColor: material.color.withOpacity(0.12),
                  valueColor: AlwaysStoppedAnimation<Color>(material.color)),
            ),
            const SizedBox(height: 12),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(color: _alertColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20)),
                child: Text(_alertText, style: TextStyle(color: _alertColor,
                    fontWeight: FontWeight.w600, fontSize: 12)),
              ),
              TextButton.icon(
                onPressed: material.level == 0 ? null : onReset,
                icon: Icon(Icons.refresh, size: 16,
                    color: material.level == 0 ? Colors.grey : material.color),
                label: Text('Vider slot', style: TextStyle(fontSize: 12,
                    color: material.level == 0 ? Colors.grey : material.color)),
                style: TextButton.styleFrom(
                  backgroundColor: material.level == 0
                      ? Colors.grey.withOpacity(0.08)
                      : material.color.withOpacity(0.10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                ),
              ),
            ]),
          ]),
        ),
      ]),
    );
  }
}
