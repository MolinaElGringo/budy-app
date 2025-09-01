// @author:     Sebastian Diaz
// Purpose:     Repository implementation for Community posts (domain).
// Comments:    Maps DTOs from remote to domain Post+User with pagination meta.
// Date:        01.09.2025
// -----------------------------------------------------------------------------------------

import 'package:application/src/features/community/data/remote/post_remote_ds.dart';
import 'package:application/src/features/community/data/mapper/post_mapper.dart';
import 'package:application/src/features/community/domain/repository/post_repository.dart';

class PostRepositoryImpl implements PostRepository {
  final PostRemoteDs _remote;
  const PostRepositoryImpl(this._remote);

  @override
  Future<FeedResult<PostWithAuthor>> fetchPage({required int page}) async {
    final dtoPage = await _remote.fetchPage(page: page);
    final items = dtoPage.items.map((e) => e.toDomain()).toList(growable: false);
    return FeedResult<PostWithAuthor>(
      items: items,
      page: dtoPage.page,
      pageSize: dtoPage.pageSize,
      totalPosts: dtoPage.totalPosts,
    );
  }
}
