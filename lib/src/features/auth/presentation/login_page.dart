// @author:     Sebastian Diaz
// Purpose:     Login page for user authentication.
// Comments:    -
// Date:        27.08.2025
// -----------------------------------------------------------------------------------------

import 'package:flutter/material.dart';
import '../../../app/app_services.dart';
import '../../../app/navigation/routes.dart';
import '../../../core/domain/entities/user.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _pwdCtrl = TextEditingController();

  bool _loading = false;
  String? _error;
  User? _user;

  Future<void> _onLogin() async {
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
      await auth.signIn(
        email: _emailCtrl.text.trim(),
        password: _pwdCtrl.text,
      );
      if (mounted) _goHome();
    } catch (e) {
      setState(() => _error = 'Erreur: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _goToSignUp() {
    Navigator.of(context).pushNamed(AppRoutes.signup);
  }

  void _goHome() {
    Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.garden, (r) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Connexion')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _emailCtrl,
                decoration: const InputDecoration(labelText: 'Email'),
                validator: (v) => v != null && v.contains('@') ? null : 'Invalid email',
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _pwdCtrl,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Password'),
                validator: (v) => v != null && v.length >= 4 ? null : 'Minimum 4 characters',
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _loading ? null : _onLogin,
                child: _loading
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator())
                    : const Text('Connect'),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: _goToSignUp,
                child: const Text("Create an account"),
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
