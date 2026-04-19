import 'package:flutter/material.dart';

// ═══════════════════════════════════════════════════════════════════
// COULEURS & THÈME
// ═══════════════════════════════════════════════════════════════════
const Color kPrimary  = Color(0xFF1A73E8);
const Color kAccent   = Color(0xFF00BFA5);
const Color kBg       = Color(0xFFF8FAFF);
const Color kText     = Color(0xFF1C1C2E);
const Color kSubText  = Color(0xFF8E8E9A);

const Map<String, Color> kMaterialColors = {
  'Plastique':       Color(0xFF2196F3),
  'Métal':           Color(0xFF78909C),
  'Verre':           Color(0xFF26C6DA),
  'Papier & Carton': Color(0xFFFFB300),
  'Organique':       Color(0xFF66BB6A),
  'Bois':            Color(0xFF8D6E63),
  'Électronique':    Color(0xFF7C4DFF),
  'Non recyclable':  Color(0xFFEF5350),
  'Aluminium':       Color(0xFF90A4AE),
  'Autre':           Color(0xFFBDBDBD),
};

const Map<String, IconData> kMaterialIcons = {
  'Plastique':       Icons.water_drop_outlined,
  'Métal':           Icons.hardware,
  'Verre':           Icons.wine_bar,
  'Papier & Carton': Icons.description_outlined,
  'Organique':       Icons.eco,
  'Bois':            Icons.forest,
  'Électronique':    Icons.devices,
  'Non recyclable':  Icons.delete_outline,
  'Aluminium':       Icons.circle_outlined,
  'Autre':           Icons.category_outlined,
};

Color getColor(String name) => kMaterialColors[name] ?? const Color(0xFFBDBDBD);
IconData getIcon(String name) => kMaterialIcons[name] ?? Icons.category_outlined;
