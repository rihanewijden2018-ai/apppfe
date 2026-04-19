import 'package:flutter/material.dart';
import 'core/constants.dart';
import 'models/auth_profile.dart';
import 'services/supabase_service.dart';
import 'views/login_page.dart';
import 'views/main_page.dart';

// ═══════════════════════════════════════════════════════════════════
// APP ROOT
// ═══════════════════════════════════════════════════════════════════
class SmartSorterApp extends StatelessWidget {
  const SmartSorterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart Sorter',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: kPrimary),
        fontFamily: 'Roboto',
        useMaterial3: true,
        scaffoldBackgroundColor: kBg,
      ),
      home: supabase.auth.currentSession != null
          ? const RoleRouter()
          : const LoginPage(),
    );
  }
}

// ─── Router qui récupère le rôle et redirige ──────────────────────
class RoleRouter extends StatefulWidget {
  const RoleRouter({super.key});
  @override
  State<RoleRouter> createState() => _RoleRouterState();
}

class _RoleRouterState extends State<RoleRouter> {
  @override
  void initState() {
    super.initState();
    _route();
  }

  Future<void> _route() async {
    try {
      final uid = supabase.auth.currentUser?.id;
      if (uid == null) { _toLogin(); return; }

      final data = await supabase
          .from('profiles')
          .select()
          .eq('id', uid)
          .maybeSingle();

      final profile = data != null
          ? AuthProfile.fromMap(data)
          : AuthProfile(id: uid, role: 'ouvrier', fullName: '');

      if (!mounted) return;
      Navigator.pushReplacement(context,
          MaterialPageRoute(builder: (_) => MainPage(profile: profile)));
    } catch (_) {
      _toLogin();
    }
  }

  void _toLogin() {
    if (!mounted) return;
    Navigator.pushReplacement(context,
        MaterialPageRoute(builder: (_) => const LoginPage()));
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator(color: kPrimary)),
    );
  }
}
