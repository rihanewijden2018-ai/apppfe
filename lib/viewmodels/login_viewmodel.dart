import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/auth_profile.dart';
import '../services/supabase_service.dart';

class LoginViewModel extends ChangeNotifier {
  bool _loading = false;
  String? _errorMsg;

  bool get loading => _loading;
  String? get errorMsg => _errorMsg;

  Future<AuthProfile?> login(String email, String password) async {
    if (email.isEmpty || password.isEmpty) {
      _errorMsg = 'Veuillez remplir tous les champs';
      notifyListeners();
      return null;
    }

    _loading = true;
    _errorMsg = null;
    notifyListeners();

    try {
      final res = await supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );

      final uid = res.user?.id;
      if (uid == null) throw Exception('Utilisateur introuvable');

      // ── Récupérer le rôle depuis la table profiles ────────────
      final data = await supabase
          .from('profiles')
          .select()
          .eq('id', uid)
          .maybeSingle();

      final profile = data != null
          ? AuthProfile.fromMap(data)
          : AuthProfile(id: uid, role: 'ouvrier', fullName: email);

      return profile;
    } on AuthException catch (e) {
      _errorMsg = _translateError(e.message);
      _loading = false;
      notifyListeners();
      return null;
    } catch (e) {
      _errorMsg = 'Erreur de connexion. Vérifiez votre internet.';
      _loading = false;
      notifyListeners();
      return null;
    }
  }

  String _translateError(String msg) {
    if (msg.contains('Invalid login'))      return 'Email ou mot de passe incorrect';
    if (msg.contains('Email not confirmed')) return 'Vérifiez votre email de confirmation';
    if (msg.contains('Too many requests'))   return 'Trop de tentatives. Attendez un moment.';
    return 'Erreur : $msg';
  }
}
