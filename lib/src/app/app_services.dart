// InheritedWidget simple pour exposer des services globaux.
// (Garde-le si tu l'utilises déjà; sinon tu pourras migrer vers Riverpod plus tard.)
import 'package:flutter/widgets.dart';
import '../features/auth/data/auth_repository.dart';
import '../features/plants/data/plant_service.dart';
import 'app_config.dart';

class AppServices extends InheritedWidget {
  final AuthService auth;
  final PlantService plantService;
  final AppConfig config;

  const AppServices({
    super.key,
    required this.auth,
    required this.plantService,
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
      auth != old.auth || plantService != old.plantService || config != old.config;
}
