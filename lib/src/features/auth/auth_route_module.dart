// @author:     Sebastian Diaz
// Purpose:
// Comments:
// Date:        27.08.2025
// -----------------------------------------------------------------------------------------


// lib/features/auth/auth_route_module.dart

import '../../app/navigation/route_module.dart';
import '../../app/navigation/routes.dart';
import 'presentation/login_page.dart';
import 'presentation/signup_page.dart';

class AuthRoutes implements RouteModule {
  @override
  RouteBuilderMap get routes => {
    AppRoutes.login: (_) => const LoginPage(),
    AppRoutes.signup: (_) => const SignUpPage(),
  };
}
