// @author:     Sebastian Diaz
// Purpose:     Remote data source for Community feature.
// Comments:    Matches Swagger: GET /community/posts?page=N -> { page, pagesize, total_number_posts, posts:[...] }.
// Date:        01.09.2025
// -----------------------------------------------------------------------------------------

import 'dart:convert';

import 'package:application/src/core/network/api_client.dart';
import 'package:application/src/core/network/api_client_extensions.dart';
import 'package:application/src/features/community/data/remote/dto/post_dto.dart';

class PostRemoteDs {
  final ApiClient _client;
  const PostRemoteDs(this._client);

  /// Fetch a single page from the backend (1-based).
  Future<FeedPageDto> fetchPage({required int page}) async {
    // Build the query in the path; extension prefixes domain/base url.
    final res = await _client.getJsonP('/community/posts?page=$page');

    final map = (res is Map) ? Map<String, dynamic>.from(res as Map) : <String, dynamic>{};
    final postsJson = (map['posts'] is List) ? (map['posts'] as List) : const <dynamic>[];

    final items = postsJson
        .map((e) => PostDto.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList(growable: false);

    // Swagger uses "pagesize" (lowercase). Handle "pageSize" too, just in case.
    final pageSize = ((map['pagesize'] ?? map['pageSize']) as num?)?.toInt() ?? 10;
    final total = (map['total_number_posts'] is num)
        ? (map['total_number_posts'] as num).toInt()
        : items.length;

    return FeedPageDto(
      page: (map['page'] is num) ? (map['page'] as num).toInt() : page,
      pageSize: pageSize,
      totalPosts: total,
      items: items,
    );
  }
}

/// Page envelope for feed pagination.
class FeedPageDto {
  final int page;              // 1-based
  final int pageSize;
  final int totalPosts;
  final List<PostDto> items;

  const FeedPageDto({
    required this.page,
    required this.pageSize,
    required this.totalPosts,
    required this.items,
  });

  int get totalPages {
    if (pageSize <= 0) return 1;
    final t = (totalPosts / pageSize).ceil();
    return t < 1 ? 1 : t;
  }

  bool get hasNext => page < totalPages;
}
