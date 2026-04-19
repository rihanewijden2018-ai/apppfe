import 'package:flutter/material.dart';
import '../models/material_item.dart';
import '../services/supabase_service.dart';

class StatisticsViewModel extends ChangeNotifier {
  List<MaterialItem> _materials = [];
  bool _loading = true;

  List<MaterialItem> get materials => _materials;
  bool get loading => _loading;

  Future<void> load() async {
    _loading = true;
    notifyListeners();
    try {
      final data = await supabase.from('materials').select()
          .order('count', ascending: false);
      _materials = (data as List).map((e) => MaterialItem.fromMap(e)).toList();
      _loading = false;
      notifyListeners();
    } catch (e) {
      _loading = false;
      notifyListeners();
    }
  }
}
