import 'package:flutter/material.dart';
import '../models/material_item.dart';
import '../models/detection_item.dart';
import '../services/supabase_service.dart';

class DashboardViewModel extends ChangeNotifier {
  List<MaterialItem> _materials = [];
  List<DetectionItem> _detections = [];
  bool _loading = true;

  List<MaterialItem> get materials => _materials;
  List<DetectionItem> get detections => _detections;
  bool get loading => _loading;

  Future<void> loadData() async {
    _loading = true;
    notifyListeners();
    try {
      final matData = await supabase.from('materials').select().order('name');
      final detData = await supabase.from('detections').select()
          .order('detected_at', ascending: false).limit(5);
      _materials  = (matData as List).map((e) => MaterialItem.fromMap(e)).toList();
      _detections = (detData as List).map((e) => DetectionItem.fromMap(e)).toList();
      _loading = false;
      notifyListeners();
    } catch (e) {
      _loading = false;
      notifyListeners();
    }
  }

  List<MaterialItem> get alertMaterials =>
      _materials.where((m) => m.level >= 0.85).toList();
}
