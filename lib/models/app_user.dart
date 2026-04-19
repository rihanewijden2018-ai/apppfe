import 'package:flutter/material.dart';
import '../core/constants.dart';

// ─── Modèle AppUser ──────────────────────────────────────
// Table Supabase : app_users
// Colonnes : id (uuid), full_name (text), email (text), phone (text),
//            poste (text), role (text: 'ouvrier'/'responsable'),
//            actif (bool), created_at (timestamptz)
// ──────────────────────────────────────────────────────────
class AppUser {
  final String id;
  final String fullName;
  final String email;
  final String phone;
  final String poste;
  final String role; // 'ouvrier' ou 'responsable'
  final bool actif;
  final DateTime? createdAt;

  AppUser({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.poste,
    required this.role,
    required this.actif,
    this.createdAt,
  });

  factory AppUser.fromMap(Map<String, dynamic> map) {
    return AppUser(
      id:        map['id'] ?? '',
      fullName:  map['full_name'] ?? '',
      email:     map['email'] ?? '',
      phone:     map['phone'] ?? '',
      poste:     map['poste'] ?? '',
      role:      map['role'] ?? 'ouvrier',
      actif:     map['actif'] ?? true,
      createdAt: map['created_at'] != null
          ? DateTime.tryParse(map['created_at'])
          : null,
    );
  }

  String get roleLabel => role == 'responsable' ? 'Resp. Production' : 'Ouvrier';

  Color get roleColor => role == 'responsable' ? kPrimary : kAccent;

  IconData get roleIcon =>
      role == 'responsable' ? Icons.manage_accounts : Icons.engineering;
}
