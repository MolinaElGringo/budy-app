// Application root: provides shared services and sets up MaterialApp (theme, home, router, etc.).

import 'package:flutter/material.dart';
import 'app_services.dart';
import '../features/auth/data/auth_serv_imp.dart';
import '../features/auth/data/auth_service.dart';
import '../features/auth/presentation/login_page.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Create service instances ONCE at the top of the tree.
    // Later, you can inject real implementations (Firebase/REST) here.
    final AuthService auth = AuthServiceImpl();

    return AppServices(
      auth: auth,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Budy',
        theme: ThemeData(
          // Centralize colors/typography in src/app/theme.dart if you want.
          useMaterial3: true,
          colorSchemeSeed: Colors.teal,
        ),
        // For now we start on the Login page.
        // When your router is ready, replace with MaterialApp.router.
        home: const LoginPage(),
      ),
    );
  }
}
