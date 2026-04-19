import 'package:flutter/material.dart';
import '../models/app_user.dart';
import '../services/supabase_service.dart';

class UsersViewModel extends ChangeNotifier {
  final String targetRole;

  List<AppUser> _users = [];
  List<AppUser> _filtered = [];
  bool _loading = true;

  UsersViewModel({required this.targetRole});

  List<AppUser> get users => _users;
  List<AppUser> get filtered => _filtered;
  bool get loading => _loading;

  Future<void> load() async {
    _loading = true;
    notifyListeners();
    try {
      final data = await supabase
          .from('app_users')
          .select()
          .eq('role', targetRole)
          .order('full_name');
      _users    = (data as List).map((e) => AppUser.fromMap(e)).toList();
      _filtered = List.from(_users);
      _loading  = false;
      notifyListeners();
    } catch (e) {
      _loading = false;
      notifyListeners();
    }
  }

  void filter(String query) {
    final q = query.toLowerCase();
    _filtered = _users.where((u) =>
      u.fullName.toLowerCase().contains(q) ||
          u.email.toLowerCase().contains(q) ||
          u.poste.toLowerCase().contains(q)
    ).toList();
    notifyListeners();
  }

  /// Supprime un utilisateur. Retourne true si succès.
  Future<bool> delete(AppUser user) async {
    try {
      await supabase.from('app_users').delete().eq('id', user.id);
      await load();
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Sauvegarde (création ou mise à jour). Retourne true si succès.
  Future<bool> save({
    AppUser? existingUser,
    required String fullName,
    required String email,
    required String phone,
    required String poste,
    required bool actif,
  }) async {
    final data = {
      'full_name': fullName,
      'email':     email,
      'phone':     phone,
      'poste':     poste,
      'role':      targetRole,
      'actif':     actif,
    };

    try {
      if (existingUser != null) {
        await supabase.from('app_users').update(data).eq('id', existingUser.id);
      } else {
        await supabase.from('app_users').insert(data);
      }
      return true;
    } catch (e) {
      return false;
    }
  }
}
