// @author:     Sebastian Diaz
// Purpose:     Login screen using Riverpod for config and authentication.
// Comments:    Replaces AppServices.of(context) with ref.read(appConfigProvider) and ref.read(authRepositoryProvider).
// Date:        28.08.2025
// -----------------------------------------------------------------------------------------

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:application/src/app/navigation/routes.dart';
import 'package:application/src/app/navigation/navigation_service.dart';
import 'package:application/src/app/app_providers.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _idCtrl = TextEditingController();   // email OR username
  final _pwdCtrl = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _idCtrl.dispose();
    _pwdCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final cfg  = ref.read(appConfigProvider);
    if (cfg.skipAuth) {
      _goHome();
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    final auth = ref.read(authRepositoryProvider);
    try {
      await auth.signIn(
        identifier: _idCtrl.text.trim(), // backend expects 'username'
        password: _pwdCtrl.text,
      );
      if (mounted) _goHome();
    } catch (e) {
      if (mounted) {
        setState(() => _error = 'Login failed');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Login failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _goHome() {
    NavigationService.replaceWith(AppRoutes.garden);
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Connexion')),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Mixed identifier
              TextFormField(
                controller: _idCtrl,
                decoration: const InputDecoration(labelText: 'Email or username'),
                textInputAction: TextInputAction.next,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Required';
                  final x = v.trim();
                  final looksLikeEmail = x.contains('@') && x.contains('.');
                  if (!looksLikeEmail && x.length < 3) return 'At least 3 characters';
                  return null;
                },
              ),
              const SizedBox(height: 12),

              // Password
              TextFormField(
                controller: _pwdCtrl,
                decoration: const InputDecoration(labelText: 'Password'),
                obscureText: true,
                onFieldSubmitted: (_) => _submit(),
                validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _loading ? null : _submit,
                  child: _loading
                      ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                      : const Text('Connect'),
                ),
              ),

              if (_error != null) ...[
                const SizedBox(height: 8),
                Text(_error!, style: t.bodySmall?.copyWith(color: Colors.red)),
              ],

              const SizedBox(height: 12),
              TextButton(
                onPressed: () => NavigationService.navigateTo(AppRoutes.signup),
                child: const Text('Create an account'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
