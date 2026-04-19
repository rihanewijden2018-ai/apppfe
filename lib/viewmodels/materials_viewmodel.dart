import 'package:flutter/material.dart';
import '../models/material_item.dart';
import '../services/supabase_service.dart';

class MaterialsViewModel extends ChangeNotifier {
  List<MaterialItem> _materials = [];
  bool _loading = true;

  List<MaterialItem> get materials => _materials;
  bool get loading => _loading;

  Future<void> load() async {
    _loading = true;
    notifyListeners();
    try {
      final data = await supabase.from('materials').select().order('name');
      _materials = (data as List).map((e) => MaterialItem.fromMap(e)).toList();
      _loading = false;
      notifyListeners();
    } catch (e) {
      _loading = false;
      notifyListeners();
    }
  }

  /// Reset un slot (level → 0). Retourne true si succès.
  Future<bool> resetSlot(MaterialItem material) async {
    try {
      await supabase.from('materials').update({'level': 0.0}).eq('id', material.id);
      await load();
      return true;
    } catch (_) {
      return false;
    }
  }
}
