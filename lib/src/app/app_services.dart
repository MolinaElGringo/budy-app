// @author:     Sebastian Diaz
// Purpose:     Exposes global services via an InheritedWidget.
// Comments:    -
// Date:        27.08.2025
// -----------------------------------------------------------------------------------------

// InheritedWidget simple pour exposer des services globaux.
// (Garde-le si tu l'utilises déjà; sinon tu pourras migrer vers Riverpod plus tard.)

import 'package:flutter/widgets.dart';
import '../features/auth/data/auth_repository.dart';
import 'app_config.dart';

class AppServices extends InheritedWidget {
  final AuthService auth;
  final AppConfig config;

  const AppServices({
    super.key,
    required this.auth,
    required this.config,
    required super.child,
  });

  static AppServices of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppServices>();
    assert(scope != null, 'AppServices not found in the widgets tree.');
    return scope!;
  }

  @override
  bool updateShouldNotify(AppServices old) =>
      auth != old.auth || config != old.config;
}
