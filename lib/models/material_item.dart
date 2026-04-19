import 'package:flutter/material.dart';
import '../core/constants.dart';

class MaterialItem {
  final String id;
  final String name;
  final double level;
  final int count;

  MaterialItem({required this.id, required this.name,
    required this.level, required this.count});

  factory MaterialItem.fromMap(Map<String, dynamic> map) {
    return MaterialItem(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      level: (map['level'] ?? 0).toDouble(),
      count: (map['count'] ?? 0).toInt(),
    );
  }

  Color get color => getColor(name);
  IconData get icon => getIcon(name);
}
