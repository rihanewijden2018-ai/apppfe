import 'package:flutter/material.dart';
import '../models/material_item.dart';
import 'constants.dart';

// ═══════════════════════════════════════════════════════════════════
// NOTIFICATION HELPER
// ═══════════════════════════════════════════════════════════════════
void showSlotNotification(BuildContext context, MaterialItem m) {
  final isFullAlert = m.level >= 1.0;
  final color = isFullAlert ? Colors.red : Colors.orange;
  final icon  = isFullAlert ? Icons.dangerous : Icons.warning_amber;
  final msg   = isFullAlert
      ? '🚨 Slot ${m.name} est PLEIN ! Videz-le immédiatement.'
      : '⚠️ Slot ${m.name} est presque plein (${(m.level * 100).toInt()}%)';

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Row(children: [
        Icon(icon, color: Colors.white),
        const SizedBox(width: 10),
        Expanded(child: Text(msg,
            style: const TextStyle(fontWeight: FontWeight.w600))),
      ]),
      backgroundColor: color,
      duration: const Duration(seconds: 5),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.all(12),
    ),
  );
}

// ═══════════════════════════════════════════════════════════════════
// SHARED APP BAR
// ═══════════════════════════════════════════════════════════════════
AppBar buildAppBar(String title) {
  return AppBar(
    backgroundColor: Colors.white, elevation: 0,
    automaticallyImplyLeading: false,
    title: Text(title,
        style: const TextStyle(fontWeight: FontWeight.bold, color: kText, fontSize: 20)),
    bottom: PreferredSize(preferredSize: const Size.fromHeight(1),
        child: Container(height: 1, color: const Color(0xFFE8ECF4))),
  );
}
