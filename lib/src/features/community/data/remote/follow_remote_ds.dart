// author:     Sebastian Diaz
// purpose:    Follow/Unfollow + username → id + follow status lookups.
// notes:      Uses your ApiClient helpers (P/PQ). Robust username→id resolution.
// date:       2025-09-03
// -----------------------------------------------------------------------------------------

import 'package:application/src/core/network/api_client.dart';
import 'package:application/src/core/network/api_client_extensions.dart';

class FollowRemoteDs {
  final ApiClient _api;
  const FollowRemoteDs(this._api);

  /// Resolve a username to a numeric user id by trying a few common routes.
  /// Returns null if not found.
  Future<int?> resolveUserId(String username) async {
    final u = username.trim();
    if (u.isEmpty) return null;

    // Try likely user profile routes that return { id, username, ... } or { user: {...} }
    final paths = <String>[
      '/user/$u',
      '/users/$u',
      '/user/profile/$u',
      '/profile/$u',
    ];

    for (final p in paths) {
      try {
        final res = await _api.getJsonP(p);
        if (res is Map) {
          final m = Map<String, dynamic>.from(res);

          dynamic rawId = m['id'];
          if (rawId == null && m['user'] is Map) rawId = (m['user'] as Map)['id'];
          if (rawId == null && m['profile'] is Map) rawId = (m['profile'] as Map)['id'];

          if (rawId is num) return rawId.toInt();
          final parsed = int.tryParse(rawId?.toString() ?? '');
          if (parsed != null) return parsed;
        }
      } catch (_) {/* try next */}
    }
    return null;
  }

  /// True if *I* follow that user id.
  Future<bool> isFollowingById(int userId) async {
    final res = await _api.getJsonP('/user/following/$userId');
    if (res is Map && res['isFollowing'] is bool) return res['isFollowing'] as bool;
    return false;
  }

  /// True if that user id follows *me* (not required for the button, but handy).
  Future<bool> isFollowerById(int userId) async {
    final res = await _api.getJsonP('/user/followers/$userId');
    if (res is Map && res['isFollowing'] is bool) return res['isFollowing'] as bool;
    return false;
  }

  /// POST /user/add/{username}
  Future<void> follow(String username) async {
    await _api.postJsonP('/user/add/${username.trim()}', const <String, dynamic>{});
  }

  /// POST /user/remove/{username}
  Future<void> unfollow(String username) async {
    await _api.postJsonP('/user/remove/${username.trim()}', const <String, dynamic>{});
  }
}
