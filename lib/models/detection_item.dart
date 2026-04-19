import 'package:flutter/material.dart';
import '../core/constants.dart';

class DetectionItem {
  final String id;
  final String objectName;
  final String material;
  final int confidence;
  final DateTime detectedAt;

  DetectionItem({required this.id, required this.objectName,
    required this.material, required this.confidence, required this.detectedAt});

  factory DetectionItem.fromMap(Map<String, dynamic> map) {
    return DetectionItem(
      id: map['id'] ?? '',
      objectName: map['object_name'] ?? '',
      material: map['material'] ?? '',
      confidence: (map['confidence'] ?? 0).toInt(),
      detectedAt: DateTime.parse(map['detected_at']),
    );
  }

  Color get color => getColor(material);
  IconData get icon => getIcon(material);

  String get timeAgo {
    final diff = DateTime.now().difference(detectedAt);
    if (diff.inMinutes < 1) return 'À l\'instant';
    if (diff.inMinutes < 60) return 'Il y a ${diff.inMinutes} min';
    if (diff.inHours < 24) return 'Il y a ${diff.inHours} h';
    return 'Il y a ${diff.inDays} j';
  }
}
