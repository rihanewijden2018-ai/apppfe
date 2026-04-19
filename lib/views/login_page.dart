import 'package:flutter/material.dart';
import '../core/constants.dart';
import '../viewmodels/login_viewmodel.dart';
import 'main_page.dart';

// ═══════════════════════════════════════════════════════════════════
// LOGIN PAGE
// ═══════════════════════════════════════════════════════════════════
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailCtrl = TextEditingController();
  final _passCtrl  = TextEditingController();
  bool _obscure    = true;
  final _vm = LoginViewModel();

  @override
  void initState() {
    super.initState();
    _vm.addListener(_onVmChange);
  }

  @override
  void dispose() {
    _vm.removeListener(_onVmChange);
    _vm.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  void _onVmChange() {
    if (mounted) setState(() {});
  }

  void _login() async {
    final email    = _emailCtrl.text.trim();
    final password = _passCtrl.text.trim();

    final profile = await _vm.login(email, password);
    if (profile != null && mounted) {
      Navigator.pushReplacement(context,
          MaterialPageRoute(builder: (_) => MainPage(profile: profile)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: SingleChildScrollView(
        child: Column(children: [
          Container(
            height: 300, width: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [kPrimary, Color(0xFF0D47A1)],
                  begin: Alignment.topLeft, end: Alignment.bottomRight),
              borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(50), bottomRight: Radius.circular(50)),
            ),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              const SizedBox(height: 40),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: Colors.white24, shape: BoxShape.circle,
                    border: Border.all(color: Colors.white38, width: 2)),
                child: const Icon(Icons.recycling, color: Colors.white, size: 52),
              ),
              const SizedBox(height: 16),
              const Text('Smart Sorter',
                  style: TextStyle(color: Colors.white, fontSize: 30,
                      fontWeight: FontWeight.bold, letterSpacing: 1.2)),
              const SizedBox(height: 6),
              const Text('Système intelligent de tri des déchets',
                  style: TextStyle(color: Colors.white70, fontSize: 13)),
            ]),
          ),

          Padding(
            padding: const EdgeInsets.all(28),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const SizedBox(height: 8),
              const Text('Connexion',
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: kText)),
              const SizedBox(height: 6),
              const Text('Connectez-vous pour accéder au tableau de bord',
                  style: TextStyle(color: kSubText, fontSize: 13)),
              const SizedBox(height: 30),

              _buildTextField(controller: _emailCtrl, label: 'Email',
                  hint: 'admin@smartsorter.com', icon: Icons.email_outlined, obscure: false),
              const SizedBox(height: 16),
              _buildTextField(
                controller: _passCtrl, label: 'Mot de passe',
                hint: '••••••••', icon: Icons.lock_outline, obscure: _obscure,
                suffix: IconButton(
                  icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility, color: kSubText),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
              ),

              if (_vm.errorMsg != null) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.red.withOpacity(0.3)),
                  ),
                  child: Row(children: [
                    const Icon(Icons.error_outline, color: Colors.red, size: 18),
                    const SizedBox(width: 8),
                    Expanded(child: Text(_vm.errorMsg!,
                        style: const TextStyle(color: Colors.red, fontSize: 13))),
                  ]),
                ),
              ],

              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity, height: 54,
                child: ElevatedButton(
                  onPressed: _vm.loading ? null : _login,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kPrimary, foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    elevation: 5,
                  ),
                  child: _vm.loading
                      ? const SizedBox(width: 24, height: 24,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                      : const Text('Se connecter',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            ]),
          ),
        ]),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label, required String hint,
    required IconData icon, required bool obscure, Widget? suffix,
  }) {
    return TextField(
      controller: controller, obscureText: obscure,
      keyboardType: obscure ? TextInputType.visiblePassword : TextInputType.emailAddress,
      decoration: InputDecoration(
        labelText: label, hintText: hint,
        prefixIcon: Icon(icon, color: kPrimary), suffixIcon: suffix,
        filled: true, fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFE8ECF4))),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: kPrimary, width: 2)),
      ),
    );
  }
}
