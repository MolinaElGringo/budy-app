// @author:     Sebastian Diaz
// Purpose:     Provides a Riverpod StateProvider to manage the app's ThemeMode.
// Comments:    -
// Date:        27.08.2025
// -----------------------------------------------------------------------------------------

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// ThemeMode (modifiable plus tard depuis un Toggle).
final themeModeProvider = StateProvider<ThemeMode>((ref) => ThemeMode.dark);
