// @author:     Sebastian Diaz
// Purpose:     Main entry point with Riverpod ProviderScope (removes AppServices and Bootstrap).
// Comments:    Only MyApp remains from app/app.dart, injected via ProviderScope.
// Date:        28.08.2025
// -----------------------------------------------------------------------------------------

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'src/app/app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: MyApp()));
}
