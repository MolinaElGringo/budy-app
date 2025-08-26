import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// ThemeMode (modifiable plus tard depuis un Toggle).
final themeModeProvider = StateProvider<ThemeMode>((ref) => ThemeMode.system);
