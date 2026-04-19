import 'package:flutter/material.dart';
import '../core/constants.dart';
import '../models/app_user.dart';
import '../services/supabase_service.dart';

class UserFormDialog extends StatefulWidget {
  final AppUser? existingUser;
  final String defaultRole;
  const UserFormDialog({super.key, this.existingUser, required this.defaultRole});
  @override
  State<UserFormDialog> createState() => _UserFormDialogState();
}

class _UserFormDialogState extends State<UserFormDialog> {
  final _nameCtrl  = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _posteCtrl = TextEditingController();
  bool _actif   = true;
  bool _saving  = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (widget.existingUser != null) {
      final u = widget.existingUser!;
      _nameCtrl.text  = u.fullName;
      _emailCtrl.text = u.email;
      _phoneCtrl.text = u.phone;
      _posteCtrl.text = u.poste;
      _actif          = u.actif;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose(); _emailCtrl.dispose();
    _phoneCtrl.dispose(); _posteCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_nameCtrl.text.trim().isEmpty) {
      setState(() => _error = 'Le nom est obligatoire');
      return;
    }
    setState(() { _saving = true; _error = null; });

    final data = {
      'full_name': _nameCtrl.text.trim(),
      'email':     _emailCtrl.text.trim(),
      'phone':     _phoneCtrl.text.trim(),
      'poste':     _posteCtrl.text.trim(),
      'role':      widget.defaultRole,
      'actif':     _actif,
    };

    try {
      if (widget.existingUser != null) {
        await supabase.from('app_users').update(data).eq('id', widget.existingUser!.id);
      } else {
        await supabase.from('app_users').insert(data);
      }
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      setState(() { _error = 'Erreur : $e'; _saving = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existingUser != null;
    final accent = widget.defaultRole == 'responsable' ? kPrimary : kAccent;
    final title  = isEdit
        ? 'Modifier ${widget.defaultRole}'
        : 'Ajouter un ${widget.defaultRole}';

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Container(padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                      color: accent.withOpacity(0.12), shape: BoxShape.circle),
                  child: Icon(isEdit ? Icons.edit : Icons.person_add, color: accent, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(child: Text(title,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: kText))),
                IconButton(icon: const Icon(Icons.close, color: kSubText),
                    onPressed: () => Navigator.pop(context, false)),
              ]),
              const SizedBox(height: 20),
              _FormField(controller: _nameCtrl,  label: 'Nom complet *',
                  icon: Icons.person_outline,  accent: accent),
              const SizedBox(height: 12),
              _FormField(controller: _emailCtrl, label: 'Email',
                  icon: Icons.email_outlined,
                  type: TextInputType.emailAddress, accent: accent),
              const SizedBox(height: 12),
              _FormField(controller: _phoneCtrl, label: 'Téléphone',
                  icon: Icons.phone_outlined,
                  type: TextInputType.phone, accent: accent),
              const SizedBox(height: 12),
              _FormField(controller: _posteCtrl, label: 'Poste / Fonction',
                  icon: Icons.work_outline, accent: accent),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                decoration: BoxDecoration(color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE8ECF4))),
                child: Row(children: [
                  Icon(Icons.toggle_on_outlined, color: accent, size: 20),
                  const SizedBox(width: 8),
                  const Expanded(child: Text('Actif',
                      style: TextStyle(color: kText, fontSize: 14))),
                  Switch(value: _actif, onChanged: (v) => setState(() => _actif = v),
                      activeColor: accent),
                ]),
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Container(padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10)),
                  child: Text(_error!, style: const TextStyle(color: Colors.red, fontSize: 13)),
                ),
              ],
              const SizedBox(height: 20),
              SizedBox(width: double.infinity, height: 50,
                child: ElevatedButton(
                  onPressed: _saving ? null : _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accent, foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                  child: _saving
                      ? const SizedBox(width: 22, height: 22,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                      : Text(isEdit ? 'Enregistrer' : 'Ajouter',
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                ),
              ),
            ]),
      ),
    );
  }
}

class _FormField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final TextInputType type;
  final Color accent;
  const _FormField({required this.controller, required this.label,
    required this.icon, this.type = TextInputType.text, required this.accent});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller, keyboardType: type,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: accent, size: 20),
        filled: true, fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFE8ECF4))),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: accent, width: 2)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }
}
