import 'package:flutter/material.dart';
import '../models/detection_item.dart';
import '../services/supabase_service.dart';

class DetectionViewModel extends ChangeNotifier {
  List<DetectionItem> _detections = [];
  bool _loading = true;

  List<DetectionItem> get detections => _detections;
  bool get loading => _loading;

  Future<void> load() async {
    _loading = true;
    notifyListeners();
    try {
      final data = await supabase.from('detections').select()
          .order('detected_at', ascending: false).limit(20);
      _detections = (data as List).map((e) => DetectionItem.fromMap(e)).toList();
      _loading = false;
      notifyListeners();
    } catch (e) {
      _loading = false;
      notifyListeners();
    }
  }
}
