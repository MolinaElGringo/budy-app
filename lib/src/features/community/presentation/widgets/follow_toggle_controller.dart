// author:     Sebastian Diaz
// purpose:    State management for Follow/Unfollow toggle by username.
// comments:   Adds `toggling` guard, reconciles state after errors.
// date:       04.09.2025
// -----------------------------------------------------------------------------------------

import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:application/src/features/community/data/remote/follow_remote_ds.dart';
import '../community_providers.dart';

// ---- STATE -------------------------------------------------------------------

class FollowToggleState {
  final String query;         // typed username
  final bool checking;        // querying server for status
  final bool toggling;        // sending follow/unfollow
  final bool exists;          // username resolved (API responded OK)
  final bool? isFollowing;    // true = I follow them, false = I don't, null = unknown
  final Object? error;        // last error (if any)

  const FollowToggleState({
    required this.query,
    required this.checking,
    required this.toggling,
    required this.exists,
    required this.isFollowing,
    this.error,
  });

  FollowToggleState copy({
    String? query,
    bool? checking,
    bool? toggling,
    bool? exists,
    bool? isFollowing,
    Object? error = const _NoErr(),
  }) {
    return FollowToggleState(
      query: query ?? this.query,
      checking: checking ?? this.checking,
      toggling: toggling ?? this.toggling,
      exists: exists ?? this.exists,
      isFollowing: isFollowing ?? this.isFollowing,
      error: error is _NoErr ? this.error : error,
    );
  }

  static const empty = FollowToggleState(
    query: '',
    checking: false,
    toggling: false,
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
      toggling: false,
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
        final following = await _ds.isFollowing(trimmed);
        state = state.copy(
          checking: false,
          exists: true,
          isFollowing: following,
          error: null,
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
    if (state.toggling || !state.exists || u.isEmpty) return;

    final wantUnfollow = state.isFollowing == true;
    state = state.copy(toggling: true, error: null);

    try {
      if (wantUnfollow) {
        await _ds.unfollow(u);
      } else {
        await _ds.follow(u);
      }
      // optimistic update
      state = state.copy(
        isFollowing: !wantUnfollow,
        toggling: false,
        error: null,
      );
    } catch (e) {
      // try to reconcile with server
      try {
        final serverFollowing = await _ds.isFollowing(u);
        state = state.copy(
          isFollowing: serverFollowing,
          toggling: false,
          error: serverFollowing == !wantUnfollow ? null : e,
        );
      } catch (_) {
        state = state.copy(toggling: false, error: e);
      }
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}
