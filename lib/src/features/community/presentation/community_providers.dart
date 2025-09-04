// @author:     Sebastian Diaz
// @purpose:    Riverpod providers for Community (feed + follow toggle).
// @comments:   Clean separation: feed + follow state, no duplication.
// @date:       03.09.2025
// -----------------------------------------------------------------------------------------

import 'package:application/src/features/community/presentation/widgets/follow_toggle_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:application/src/app/app_providers.dart';

import '../data/remote/post_remote_ds.dart';
import '../data/post_repository_impl.dart';
import '../domain/repository/post_repository.dart';
import '../data/mapper/post_mapper.dart';
import '../data/remote/dto/post_detail_dto.dart';
import '../../community/data/remote/follow_remote_ds.dart';

// ---- Post feed ---------------------------------------------------------------

final postRemoteDsProvider = Provider<PostRemoteDs>((ref) {
  final api = ref.watch(apiClientProvider);
  return PostRemoteDs(api);
});

final postRepositoryProvider = Provider<PostRepository>((ref) {
  final ds = ref.watch(postRemoteDsProvider);
  return PostRepositoryImpl(ds);
});

class FeedState {
  final List<PostWithAuthor> items;
  final int page;
  final int pageSize;
  final int totalPages;
  final bool isLoading;
  final bool hasMore;
  final Object? error;

  const FeedState({
    required this.items,
    required this.page,
    required this.pageSize,
    required this.totalPages,
    required this.isLoading,
    required this.hasMore,
    this.error,
  });

  FeedState copy({
    List<PostWithAuthor>? items,
    int? page,
    int? pageSize,
    int? totalPages,
    bool? isLoading,
    bool? hasMore,
    Object? error = const _NoChange(),
  }) {
    return FeedState(
      items: items ?? this.items,
      page: page ?? this.page,
      pageSize: pageSize ?? this.pageSize,
      totalPages: totalPages ?? this.totalPages,
      isLoading: isLoading ?? this.isLoading,
      hasMore: hasMore ?? this.hasMore,
      error: error is _NoChange ? this.error : error,
    );
  }
}

class _NoChange {
  const _NoChange();
}

final feedControllerProvider =
StateNotifierProvider<FeedController, FeedState>((ref) {
  final repo = ref.watch(postRepositoryProvider);
  return FeedController(repo);
});

class FeedController extends StateNotifier<FeedState> {
  final PostRepository _repo;
  FeedController(this._repo)
      : super(const FeedState(
      items: [], page: 1, pageSize: 10, totalPages: 1, isLoading: false, hasMore: false));

  Future<void> loadFirstPage() async {
    if (state.isLoading) return;
    state = state.copy(isLoading: true, error: const _NoChange());
    try {
      final res = await _repo.fetchPage(page: 1);
      final more = (res.page < res.totalPages) || (res.items.length == res.pageSize);
      state = FeedState(
        items: res.items,
        page: res.page,
        pageSize: res.pageSize,
        totalPages: res.totalPages,
        isLoading: false,
        hasMore: more,
      );
    } catch (e) {
      state = state.copy(isLoading: false, error: e);
    }
  }

  Future<void> loadMore() async {
    if (state.isLoading || !state.hasMore) return;
    state = state.copy(isLoading: true, error: const _NoChange());
    try {
      final next = state.page + 1;
      final res = await _repo.fetchPage(page: next);
      final more = (res.page < res.totalPages) || (res.items.length == res.pageSize);
      state = FeedState(
        items: [...state.items, ...res.items],
        page: res.page,
        pageSize: res.pageSize,
        totalPages: res.totalPages,
        isLoading: false,
        hasMore: more,
      );
    } catch (e) {
      state = state.copy(isLoading: false, error: e);
    }
  }

  Future<void> jumpTo(int page) async {
    if (state.isLoading) return;
    state = state.copy(isLoading: true, error: const _NoChange());
    try {
      final res = await _repo.fetchPage(page: page);
      final more = (res.page < res.totalPages) || (res.items.length == res.pageSize);
      state = FeedState(
        items: res.items,
        page: res.page,
        pageSize: res.pageSize,
        totalPages: res.totalPages,
        isLoading: false,
        hasMore: more,
      );
    } catch (e) {
      state = state.copy(isLoading: false, error: e);
    }
  }
}

// ---- Post detail -------------------------------------------------------------

final postDetailProvider =
FutureProvider.family.autoDispose<PostDetailDto, String>((ref, postId) async {
  final ds = ref.watch(postRemoteDsProvider);
  final detail = await ds.fetchDetail(postId: postId);
  if (detail.comments.isNotEmpty) return detail;
  final extra = await ds.fetchCommentsForPost(postId: postId);
  return extra.isEmpty ? detail : detail.copyWithComments(extra);
});

// ---- Follow providers --------------------------------------------------------

final followRemoteDsProvider = Provider<FollowRemoteDs>((ref) {
  final api = ref.watch(apiClientProvider);
  return FollowRemoteDs(api);
});

final followToggleControllerProvider =
StateNotifierProvider<FollowToggleController, FollowToggleState>((ref) {
  final ds = ref.watch(followRemoteDsProvider);
  return FollowToggleController(ds);
});
