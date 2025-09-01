// @author:     Sebastian Diaz
// Purpose:     Riverpod providers for Community feature (domain entities).
// Comments:    Adds 'hasMore' logic: show "Load more" if page is full OR totalPages says there is a next.
// Date:        01.09.2025
// -----------------------------------------------------------------------------------------

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:application/src/app/app_providers.dart';

import 'package:application/src/features/community/data/remote/post_remote_ds.dart';
import 'package:application/src/features/community/data/post_repository_impl.dart';
import 'package:application/src/features/community/domain/repository/post_repository.dart';
import 'package:application/src/features/community/data/mapper/post_mapper.dart';

final postRemoteDsProvider = Provider<PostRemoteDs>((ref) {
  final api = ref.watch(apiClientProvider); // same instance as Garden/Auth
  return PostRemoteDs(api);
});

final postRepositoryProvider = Provider<PostRepository>((ref) {
  final ds = ref.watch(postRemoteDsProvider);
  return PostRepositoryImpl(ds);
});

class FeedState {
  final List<PostWithAuthor> items;
  final int page;          // 1-based
  final int pageSize;
  final int totalPages;
  final bool isLoading;
  final bool hasMore;      // <— NEW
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

class _NoChange { const _NoChange(); }

final feedControllerProvider =
StateNotifierProvider<FeedController, FeedState>((ref) {
  final repo = ref.watch(postRepositoryProvider);
  return FeedController(repo);
});

class FeedController extends StateNotifier<FeedState> {
  final PostRepository _repo;

  FeedController(this._repo)
      : super(const FeedState(
    items: [],
    page: 1,
    pageSize: 10,
    totalPages: 1,
    isLoading: false,
    hasMore: false,
  ));

  Future<void> loadFirstPage() async {
    if (state.isLoading) return;
    state = state.copy(isLoading: true, error: const _NoChange());
    try {
      final res = await _repo.fetchPage(page: 1);

      // hasMore is true if API says there’s a next page OR current page is full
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
      state = state.copy(isLoading: false, error: e, hasMore: false);
    }
  }

  Future<void> loadMore() async {
    if (state.isLoading || !state.hasMore) return;
    state = state.copy(isLoading: true, error: const _NoChange());
    try {
      final next = state.page + 1;
      final res = await _repo.fetchPage(page: next);

      final more = (res.page < res.totalPages) || (res.items.length == res.pageSize);

      state = state.copy(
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

  Future<void> jumpTo(int targetPage) async {
    if (state.isLoading) return;
    state = state.copy(isLoading: true, error: const _NoChange());
    try {
      final res = await _repo.fetchPage(page: targetPage);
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
