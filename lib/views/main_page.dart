import 'package:flutter/material.dart';
import '../core/constants.dart';
import '../models/auth_profile.dart';
import '../services/supabase_service.dart';
import 'login_page.dart';
import 'dashboard_page.dart';
import 'materials_page.dart';
import 'detection_page.dart';
import 'statistics_page.dart';
import 'users_list_page.dart';
import 'gestion_page.dart';

// ═══════════════════════════════════════════════════════════════════
// MAIN PAGE — ADAPTÉE AU RÔLE
// ═══════════════════════════════════════════════════════════════════
class MainPage extends StatefulWidget {
  final AuthProfile profile;
  const MainPage({super.key, required this.profile});
  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _index = 0;

  // Pages selon le rôle
  List<Widget> get _pages {
    final base = <Widget>[
      const DashboardPage(),
      const MaterialsPage(),
      const DetectionPage(),
      const StatisticsPage(),
    ];
    if (widget.profile.role == 'responsable') {
      base.add(const UsersListPage(targetRole: 'ouvrier'));
    }
    if (widget.profile.role == 'admin') {
      base.add(const GestionPage());
    }
    return base;
  }

  // Destinations de navigation selon le rôle
  List<NavigationDestination> get _destinations {
    final base = <NavigationDestination>[
      const NavigationDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home, color: kPrimary),
          label: 'Accueil'),
      const NavigationDestination(
          icon: Icon(Icons.category_outlined),
          selectedIcon: Icon(Icons.category, color: kPrimary),
          label: 'Matériaux'),
      const NavigationDestination(
          icon: Icon(Icons.camera_alt_outlined),
          selectedIcon: Icon(Icons.camera_alt, color: kPrimary),
          label: 'Détection'),
      const NavigationDestination(
          icon: Icon(Icons.bar_chart_outlined),
          selectedIcon: Icon(Icons.bar_chart, color: kPrimary),
          label: 'Stats'),
    ];
    if (widget.profile.role == 'responsable') {
      base.add(const NavigationDestination(
          icon: Icon(Icons.people_outline),
          selectedIcon: Icon(Icons.people, color: kPrimary),
          label: 'Ouvriers'));
    }
    if (widget.profile.role == 'admin') {
      base.add(const NavigationDestination(
          icon: Icon(Icons.admin_panel_settings_outlined),
          selectedIcon: Icon(Icons.admin_panel_settings, color: Colors.deepPurple),
          label: 'Gestion'));
    }
    return base;
  }

  void _logout() async {
    await supabase.auth.signOut();
    if (!mounted) return;
    Navigator.pushReplacement(context,
        MaterialPageRoute(builder: (_) => const LoginPage()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _index == 0 ? null : null, // AppBar gérée par chaque page
      drawer: Drawer(
        child: SafeArea(
          child: Column(children: [
            // Profil connecté
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                gradient: LinearGradient(colors: [kPrimary, Color(0xFF0D47A1)],
                    begin: Alignment.topLeft, end: Alignment.bottomRight),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: widget.profile.roleColor.withOpacity(0.25),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white54, width: 2),
                  ),
                  child: Icon(widget.profile.roleIcon, color: Colors.white, size: 32),
                ),
                const SizedBox(height: 12),
                Text(
                  widget.profile.fullName.isNotEmpty
                      ? widget.profile.fullName
                      : supabase.auth.currentUser?.email ?? '',
                  style: const TextStyle(color: Colors.white,
                      fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(widget.profile.roleLabel,
                      style: const TextStyle(color: Colors.white, fontSize: 12)),
                ),
              ]),
            ),
            const SizedBox(height: 8),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text('Se déconnecter',
                  style: TextStyle(color: Colors.red, fontWeight: FontWeight.w600)),
              onTap: _logout,
            ),
          ]),
        ),
      ),
      body: Builder(builder: (ctx) {
        return Stack(children: [
          _pages[_index],
          // Bouton burger flottant pour accéder au drawer
          Positioned(
            top: MediaQuery.of(ctx).padding.top + 8,
            right: 16,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => Scaffold.of(ctx).openDrawer(),
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: widget.profile.roleColor.withOpacity(0.15),
                    shape: BoxShape.circle,
                    border: Border.all(color: widget.profile.roleColor.withOpacity(0.4)),
                  ),
                  child: Icon(widget.profile.roleIcon,
                      color: widget.profile.roleColor, size: 20),
                ),
              ),
            ),
          ),
        ]);
      }),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(color: Colors.white,
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08),
                blurRadius: 20, offset: const Offset(0, -4))]),
        child: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (i) => setState(() => _index = i),
          backgroundColor: Colors.white,
          indicatorColor: kPrimary.withOpacity(0.12),
          destinations: _destinations,
        ),
      ),
    );
  }
}
