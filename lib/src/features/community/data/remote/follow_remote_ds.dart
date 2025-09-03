// author:     Sebastian Diaz
// purpose:    Remote data source for follow/unfollow + status lookups.
// comments:   Send {} (empty JSON) on POST; never send `null`.
// date:       04.09.2025
// -----------------------------------------------------------------------------------------

import 'package:application/src/core/network/api_client.dart';
import 'package:application/src/core/network/api_client_extensions.dart';

class FollowRemoteDs {
  final ApiClient _api;
  const FollowRemoteDs(this._api);

  /// Check if *I* am following the given username.
  Future<bool> isFollowing(String username) async {
    final res = await _api.getJsonP('/user/following/${username.trim()}');
    return res['isFollowing'] == true;
  }

  /// Check if the given username follows *me* (optional).
  Future<bool> isFollower(String username) async {
    final res = await _api.getJsonP('/user/followers/${username.trim()}');
    return res['isFollower'] == true;
  }

  /// Follow a user by username.
  Future<void> follow(String username) async {
    // Backend parses JSON body strictly → use {} not null
    await _api.postJsonP(
      '/user/add/${username.trim()}',
      const <String, dynamic>{},
    );
  }

  /// Unfollow a user by username.
  Future<void> unfollow(String username) async {
    await _api.postJsonP(
      '/user/remove/${username.trim()}',
      const <String, dynamic>{},
    );
  }
}
