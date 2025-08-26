import 'package:flutter/material.dart';
import '../../../app/app_services.dart';
import '../../../app/navigation/routes.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});
  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _pwdCtrl = TextEditingController();
  final _usernameCtrl = TextEditingController();

  bool _loading = false;
  String? _error;

  void _goHome() =>
      Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.home, (r) => false);

  Future<void> _onSignUp() async {
    if (!_formKey.currentState!.validate()) return;

    final cfg = AppServices.of(context).config;
    if (cfg.skipAuth) {
      _goHome();
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    final auth = AppServices.of(context).auth;

    try {
      await auth.signUp(
        email: _emailCtrl.text.trim(),
        password: _pwdCtrl.text,
        username: _usernameCtrl.text.trim(),
      );
      if (mounted) _goHome();
    } catch (e) {
      setState(() => _error = 'Erreur: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Créer un compte')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _usernameCtrl,
                decoration: const InputDecoration(labelText: 'Pseudo'),
                validator: (v) => v != null && v.trim().isNotEmpty ? null : 'Requis',
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _emailCtrl,
                decoration: const InputDecoration(labelText: 'Email'),
                validator: (v) => v != null && v.contains('@') ? null : 'Email invalide',
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _pwdCtrl,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Mot de passe'),
                validator: (v) => v != null && v.length >= 6 ? null : 'Min 6 caractères',
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _loading ? null : _onSignUp,
                child: _loading
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator())
                    : const Text("S'inscrire"),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text("Déjà un compte ? Se connecter"),
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(_error!, style: const TextStyle(color: Colors.red)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
