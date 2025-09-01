// lib/src/app/app_providers.dart
// @author:     Sebastian Diaz
// Purpose:     Expose AppConfig, TokenStore, ApiClient and AuthRepository via Riverpod.
// Comments:    Single source of truth for config/network/auth dependencies.
// Date:        30.08.2025
// -----------------------------------------------------------------------------------------

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app_config.dart';

import 'package:application/src/core/auth/token_store.dart';
import 'package:application/src/core/network/api_client.dart';
import 'package:application/src/features/auth/data/auth_repository_impl.dart';

// App configuration (reads your --dart-define via AppConfig.i)
final appConfigProvider = Provider<AppConfig>((_) => AppConfig.i);

// Token storage (SharedPreferences-backed)
final tokenStoreProvider = Provider<TokenStore>((_) => TokenStorePrefs());

// Shared ApiClient
final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient(baseUrl: AppConfig.i.baseUrl);
});

// Auth repository built with the same store + same client
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final store = ref.watch(tokenStoreProvider);
  final api = ref.watch(apiClientProvider);
  return AuthRepository(store, api);
});
