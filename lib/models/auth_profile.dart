import 'package:flutter/material.dart';
import '../core/constants.dart';

// ─── Modèle AuthProfile ─────────────────────────────────
// Table Supabase : profiles
// Colonnes : id (uuid → FK auth.users.id), role (text), full_name (text)
// ──────────────────────────────────────────────────────────
class AuthProfile {
  final String id;
  final String role; // 'ouvrier', 'responsable', 'admin'
  final String fullName;

  AuthProfile({required this.id, required this.role, required this.fullName});

  factory AuthProfile.fromMap(Map<String, dynamic> map) {
    return AuthProfile(
      id:       map['id'] ?? '',
      role:     map['role'] ?? 'ouvrier',
      fullName: map['full_name'] ?? '',
    );
  }

  String get roleLabel {
    switch (role) {
      case 'admin':        return 'Administrateur';
      case 'responsable':  return 'Responsable Production';
      default:             return 'Ouvrier';
    }
  }

  Color get roleColor {
    switch (role) {
      case 'admin':       return Colors.deepPurple;
      case 'responsable': return kPrimary;
      default:            return kAccent;
    }
  }

  IconData get roleIcon {
    switch (role) {
      case 'admin':       return Icons.admin_panel_settings;
      case 'responsable': return Icons.manage_accounts;
      default:            return Icons.engineering;
    }
  }
}
