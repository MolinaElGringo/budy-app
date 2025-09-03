// @author:     Sebastian Diaz
// @purpose:    State management for Follow/Unfollow toggle by username.
// @comments:   Works directly with Swagger endpoints using {username}.
// @date:       03.09.2025
// -----------------------------------------------------------------------------------------

import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:application/src/features/community/data/remote/follow_remote_ds.dart';

import '../community_providers.dart';

// ---- STATE -------------------------------------------------------------------

class FollowToggleState {
  final String query;         // username typed
  final bool checking;        // currently checking server
  final bool exists;          // username resolved successfully
  final bool? isFollowing;    // true/false/null
  final Object? error;

  const FollowToggleState({
    required this.query,
    required this.checking,
    required this.exists,
    required this.isFollowing,
    this.error,
  });

  FollowToggleState copy({
    String? query,
    bool? checking,
    bool? exists,
    bool? isFollowing,
    Object? error = const _NoErr(),
  }) {
    return FollowToggleState(
      query: query ?? this.query,
      checking: checking ?? this.checking,
      exists: exists ?? this.exists,
      isFollowing: isFollowing ?? this.isFollowing,
      error: error is _NoErr ? this.error : error,
    );
  }

  static const empty = FollowToggleState(
    query: '',
    checking: false,
    exists: false,
    isFollowing: null,
  );
}

class _NoErr {
  const _NoErr();
}

// ---- PROVIDER ----------------------------------------------------------------

final followToggleControllerProvider =
StateNotifierProvider<FollowToggleController, FollowToggleState>((ref) {
  final ds = ref.watch(followRemoteDsProvider);
  return FollowToggleController(ds);
});

// ---- CONTROLLER ---------------------------------------------------------------

class FollowToggleController extends StateNotifier<FollowToggleState> {
  final FollowRemoteDs _ds;
  FollowToggleController(this._ds) : super(FollowToggleState.empty);

  Timer? _debounce;
  static final _pattern = RegExp(r'^[a-zA-Z0-9_.]{3,32}$');

  /// Called when the user types in the search box
  void setQuery(String q) {
    state = state.copy(
      query: q,
      checking: false,
      exists: false,
      isFollowing: null,
      error: null,
    );
    _debounce?.cancel();

    final trimmed = q.trim();
    if (trimmed.isEmpty || !_pattern.hasMatch(trimmed)) return;

    state = state.copy(checking: true);

    _debounce = Timer(const Duration(milliseconds: 350), () async {
      try {
        // Check follow status directly with username
        final following = await _ds.isFollowing(trimmed);
        state = state.copy(
          checking: false,
          exists: true, // if API replied, we consider user exists
          isFollowing: following,
        );
      } catch (e) {
        state = state.copy(
          checking: false,
          exists: false,
          isFollowing: null,
          error: e,
        );
      }
    });
  }

  /// Toggle follow/unfollow
  Future<void> toggle() async {
    final u = state.query.trim();
    if (!state.exists || u.isEmpty) return;

    if (state.isFollowing == true) {
      await _ds.unfollow(u);
      state = state.copy(isFollowing: false);
    } else {
      await _ds.follow(u);
      state = state.copy(isFollowing: true);
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}
