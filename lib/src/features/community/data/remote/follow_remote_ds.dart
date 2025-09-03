// @author:     Sebastian Diaz
// @purpose:    Remote data source for follow/unfollow + status lookups.
// @comments:   Matches Swagger spec: all endpoints use {username}.
// @date:       03.09.2025
// -----------------------------------------------------------------------------------------

import 'package:application/src/core/network/api_client.dart';
import 'package:application/src/core/network/api_client_extensions.dart';

class FollowRemoteDs {
  final ApiClient _api;
  const FollowRemoteDs(this._api);

  /// Check if *I* am following the given username.
  Future<bool> isFollowing(String username) async {
    final res = await _api.getJsonP('/user/following/${username.trim()}');
    if (res['isFollowing'] is bool) {
      return res['isFollowing'] as bool;
    }
    return false;
  }

  /// Check if the given username follows *me*.
  Future<bool> isFollower(String username) async {
    final res = await _api.getJsonP('/user/followers/${username.trim()}');
    if (res['isFollower'] is bool) {
      return res['isFollower'] as bool;
    }
    return false;
  }

  /// Follow a user by username.
  Future<void> follow(String username) async {
    await _api.postJsonP('/user/add/${username.trim()}', const <String, dynamic>{});
  }

  /// Unfollow a user by username.
  Future<void> unfollow(String username) async {
    await _api.postJsonP('/user/remove/${username.trim()}', const <String, dynamic>{});
  }
}
