// @author:     Sebastian Diaz
// Purpose:     Remote data source for Community feature.
// Comments:    Uses ApiClient prefix+query helpers; robust to shapes/casing.
// Date:        01.09.2025
// -----------------------------------------------------------------------------------------

import 'package:application/src/core/network/api_client.dart';
import 'package:application/src/core/network/api_client_extensions.dart';
import 'dto/post_dto.dart';
import 'dto/post_detail_dto.dart';
import 'dto/comment_dto.dart';

class PostRemoteDs {
  final ApiClient _client;
  const PostRemoteDs(this._client);

  /// Fetch a single page from the backend (1-based).
  Future<FeedPageDto> fetchPage({required int page}) async {
    // use helper with query instead of manual '?page='
    final map = await _client.getJsonPQ('/community/posts', query: {'page': page});

    // tolerate different shapes
    final postsRaw = map['posts'] ?? map['items'] ?? const <dynamic>[];
    final postsJson = (postsRaw is List) ? postsRaw : const <dynamic>[];

    final items = postsJson
        .map((e) => PostDto.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList(growable: false);

    // pageSize: pagesize | pageSize | page_size
    final pageSize = ((map['pagesize'] ?? map['pageSize'] ?? map['page_size']) as num?)?.toInt() ?? 10;

    // total: total_number_posts | totalPosts | total
    final total = ((map['total_number_posts'] ?? map['totalPosts'] ?? map['total']) as num?)?.toInt()
        // if backend doesn’t provide totals, degrade gracefully
        ?? items.length;

    final pageValue = (map['page'] is num) ? (map['page'] as num).toInt() : page;

    return FeedPageDto(
      page: pageValue,
      pageSize: pageSize,
      totalPosts: total,
      items: items,
    );
  }

  /// Fetch a single post with comments (if backend returns them inline).
  Future<PostDetailDto> fetchDetail({required String postId}) async {
    final map = await _client.getJsonP('/community/posts/$postId');
    return PostDetailDto.fromJson(Map<String, dynamic>.from(map));
  }

  /// Fetch comments when the detail endpoint returns none.
  /// Tries multiple shapes/endpoints:
  ///  - GET /community/posts/{id}/comments -> List or {comments:[...]}
  ///  - GET /community/comments?postId={id} -> List or {comments:[...]}/{items:[...]}
  Future<List<CommentDto>> fetchCommentsForPost({required String postId}) async {
    List<CommentDto> _parse(dynamic res) {
      if (res is List) {
        return res
            .map((e) => CommentDto.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(growable: false);
      }
      if (res is Map) {
        final map = Map<String, dynamic>.from(res);
        final raw = map['comments'] ?? map['Comments'] ?? map['items'];
        if (raw is List) {
          return raw
              .map((e) => CommentDto.fromJson(Map<String, dynamic>.from(e as Map)))
              .toList(growable: false);
        }
      }
      return const <CommentDto>[];
    }

    try {
      final r1 = await _client.getJsonP('/community/posts/$postId/comments');
      final parsed = _parse(r1);
      if (parsed.isNotEmpty) return parsed;
    } catch (_) {}

    try {
      // use helper with query to avoid manual '?postId='
      final r2 = await _client.getJsonPQ('/community/comments', query: {'postId': postId});
      final parsed = _parse(r2);
      if (parsed.isNotEmpty) return parsed;
    } catch (_) {}

    return const <CommentDto>[];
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
