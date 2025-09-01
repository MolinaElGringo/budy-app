// @author:     Sebastian Diaz
// Purpose:     Repository contract for Community posts (domain-first).
// Comments:    Returns domain objects wrapped in a paginated result.
// Date:        01.09.2025
// -----------------------------------------------------------------------------------------

import 'package:application/src/features/community/data/mapper/post_mapper.dart';

class FeedResult<T> {
  final List<T> items;
  final int page;        // 1-based
  final int pageSize;
  final int totalPosts;

  const FeedResult({
    required this.items,
    required this.page,
    required this.pageSize,
    required this.totalPosts,
  });

  int get totalPages {
    if (pageSize <= 0) return 1;
    final t = (totalPosts / pageSize).ceil();
    return t < 1 ? 1 : t; // clamp to >= 1 to handle empty feeds cleanly
  }

  bool get hasNext => page < totalPages;
}

abstract class PostRepository {
  Future<FeedResult<PostWithAuthor>> fetchPage({required int page});
}
