// author:     Sebastian Diaz
// purpose:    Follow/Unfollow + username validation + check follow state (no UI list).
// date:       2025-09-03
// -----------------------------------------------------------------------------------------

import 'package:application/src/core/network/api_client.dart';
import 'package:application/src/core/network/api_client_extensions.dart';

class FollowUserDto {
  final String username;
  final String? picture;
  const FollowUserDto({required this.username, this.picture});

  factory FollowUserDto.fromJson(Map<String, dynamic> json) {
    final u = (json['username'] ?? json['name'] ?? json['user'] ?? '').toString();
    final p = (json['picture'] ?? json['profile_picture'] ?? json['avatar'])?.toString();
    return FollowUserDto(username: u, picture: (p != null && p.isNotEmpty) ? p : null);
  }
}

class FollowRemoteDs {
  final ApiClient _api;
  const FollowRemoteDs(this._api);

  /// Username exists?
  Future<bool> validateUsername(String username) async {
    final u = username.trim();
    if (u.isEmpty) return false;

    // Try a few common endpoints
    for (final p in ['/user/$u', '/users/$u', '/user/profile/$u', '/profile/$u']) {
      try {
        final res = await _api.getJsonP(p);
        if (res is Map) {
          final m = Map<String, dynamic>.from(res);
          final found = (m['username'] ??
              m['name'] ??
              (m['profile'] is Map ? (m['profile'] as Map)['username'] : null))
              ?.toString();
          if (found != null && found.isNotEmpty) return true;
        }
      } catch (_) {/* next */}
    }
    return false;
  }

  /// Get current following (internal use to decide button label).
  Future<List<FollowUserDto>> fetchFollowing() async {
    final paths = ['/user/following', '/user/follows', '/users/following', '/users/follows'];
    for (final p in paths) {
      try {
        final res = await _api.getJsonP(p);
        Iterable raw = const [];
        if (res is List) raw = res as Iterable;
        if (res is Map) {
          final v = res['following'] ?? res['users'] ?? res['items'] ?? res['data'];
          if (v is List) raw = v;
        }
        return raw.map((e) {
          if (e is Map) return FollowUserDto.fromJson(Map<String, dynamic>.from(e));
          return FollowUserDto(username: e.toString());
        }).toList(growable: false);
      } catch (_) {/* try next */}
    }
    return const <FollowUserDto>[];
  }

  /// Am I following this username?
  Future<bool> isFollowing(String username) async {
    try {
      final list = await fetchFollowing();
      final q = username.trim().toLowerCase();
      return list.any((u) => u.username.toLowerCase() == q);
    } catch (_) {
      return false;
    }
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
