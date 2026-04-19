import 'package:flutter/material.dart';
import '../core/constants.dart';
import '../models/app_user.dart';
import '../viewmodels/users_viewmodel.dart';
import 'user_form_dialog.dart';

class UsersListPage extends StatefulWidget {
  final String targetRole;
  const UsersListPage({super.key, required this.targetRole});
  @override
  State<UsersListPage> createState() => _UsersListPageState();
}

class _UsersListPageState extends State<UsersListPage> {
  late final UsersViewModel _vm;
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _vm = UsersViewModel(targetRole: widget.targetRole);
    _vm.addListener(_onVmChange);
    _vm.load();
    _searchCtrl.addListener(() => _vm.filter(_searchCtrl.text));
  }

  @override
  void dispose() {
    _vm.removeListener(_onVmChange);
    _vm.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onVmChange() { if (mounted) setState(() {}); }

  Future<void> _delete(AppUser user) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(children: [
          Icon(Icons.delete_outline, color: Colors.red),
          SizedBox(width: 10), Text('Supprimer'),
        ]),
        content: Text('Supprimer "${user.fullName}" définitivement ?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false),
              child: const Text('Annuler')),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    final success = await _vm.delete(user);
    if (!mounted) return;
    _showSnack(success ? '${user.fullName} supprimé ✅' : 'Erreur lors de la suppression',
        success ? Colors.green : Colors.red);
  }

  void _showSnack(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg), backgroundColor: color,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.all(12),
    ));
  }

  void _openForm({AppUser? user}) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (_) => UserFormDialog(existingUser: user, defaultRole: widget.targetRole),
    );
    if (result == true) await _vm.load();
  }

  String get _pageTitle =>
      widget.targetRole == 'responsable' ? 'Responsables' : 'Ouvriers';

  Color get _accentColor =>
      widget.targetRole == 'responsable' ? kPrimary : kAccent;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        backgroundColor: Colors.white, elevation: 0,
        automaticallyImplyLeading: false,
        title: Text(_pageTitle,
            style: const TextStyle(fontWeight: FontWeight.bold, color: kText, fontSize: 20)),
        actions: [
          Padding(padding: const EdgeInsets.only(right: 12),
            child: ElevatedButton.icon(
              onPressed: () => _openForm(),
              icon: const Icon(Icons.person_add, size: 18),
              label: const Text('Ajouter'),
              style: ElevatedButton.styleFrom(
                backgroundColor: _accentColor, foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              ),
            ),
          ),
        ],
        bottom: PreferredSize(preferredSize: const Size.fromHeight(1),
            child: Container(height: 1, color: const Color(0xFFE8ECF4))),
      ),
      body: Column(children: [
        Padding(padding: const EdgeInsets.all(16),
          child: TextField(
            controller: _searchCtrl,
            decoration: InputDecoration(
              hintText: 'Rechercher un ${widget.targetRole}...',
              prefixIcon: const Icon(Icons.search, color: kSubText),
              suffixIcon: _searchCtrl.text.isNotEmpty
                  ? IconButton(icon: const Icon(Icons.clear, color: kSubText),
                  onPressed: () { _searchCtrl.clear(); _vm.filter(''); })
                  : null,
              filled: true, fillColor: Colors.white,
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
              enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: Color(0xFFE8ECF4))),
              focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: _accentColor, width: 2)),
            ),
          ),
        ),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(children: [
            Text('${_vm.filtered.length} ${widget.targetRole}(s)',
                style: const TextStyle(color: kSubText, fontSize: 13)),
          ]),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: _vm.loading
              ? const Center(child: CircularProgressIndicator(color: kPrimary))
              : _vm.filtered.isEmpty
              ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(Icons.people_outline, color: kSubText.withOpacity(0.5), size: 60),
            const SizedBox(height: 12),
            Text('Aucun ${widget.targetRole} trouvé',
                style: const TextStyle(color: kSubText, fontSize: 15)),
          ]))
              : RefreshIndicator(
            onRefresh: _vm.load,
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _vm.filtered.length,
              itemBuilder: (_, i) => _UserCard(
                user: _vm.filtered[i], accentColor: _accentColor,
                onEdit: () => _openForm(user: _vm.filtered[i]),
                onDelete: () => _delete(_vm.filtered[i]),
              ),
            ),
          ),
        ),
      ]),
    );
  }
}

class _UserCard extends StatelessWidget {
  final AppUser user;
  final Color accentColor;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  const _UserCard({required this.user, required this.accentColor,
    required this.onEdit, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05),
              blurRadius: 10, offset: const Offset(0, 4))]),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(width: 50, height: 50,
          decoration: BoxDecoration(color: accentColor.withOpacity(0.12), shape: BoxShape.circle),
          child: Center(child: Text(
            user.fullName.isNotEmpty ? user.fullName[0].toUpperCase() : '?',
            style: TextStyle(color: accentColor, fontWeight: FontWeight.bold, fontSize: 20),
          )),
        ),
        title: Text(user.fullName,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: kText)),
        subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const SizedBox(height: 3),
          if (user.poste.isNotEmpty)
            Text(user.poste, style: const TextStyle(color: kSubText, fontSize: 12)),
          if (user.email.isNotEmpty)
            Text(user.email, style: TextStyle(color: accentColor, fontSize: 12)),
          if (user.phone.isNotEmpty)
            Text(user.phone, style: const TextStyle(color: kSubText, fontSize: 12)),
        ]),
        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: user.actif ? Colors.green.withOpacity(0.12) : Colors.red.withOpacity(0.12),
              borderRadius: BorderRadius.circular(20)),
            child: Text(user.actif ? 'Actif' : 'Inactif',
                style: TextStyle(color: user.actif ? Colors.green : Colors.red,
                    fontSize: 11, fontWeight: FontWeight.w600)),
          ),
          const SizedBox(width: 4),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: kSubText),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            onSelected: (v) {
              if (v == 'edit')   onEdit();
              if (v == 'delete') onDelete();
            },
            itemBuilder: (_) => [
              PopupMenuItem(value: 'edit', child: Row(children: [
                Icon(Icons.edit_outlined, color: accentColor, size: 18),
                const SizedBox(width: 10), const Text('Modifier'),
              ])),
              const PopupMenuItem(value: 'delete', child: Row(children: [
                Icon(Icons.delete_outline, color: Colors.red, size: 18),
                SizedBox(width: 10),
                Text('Supprimer', style: TextStyle(color: Colors.red)),
              ])),
            ],
          ),
        ]),
      ),
    );
  }
}
