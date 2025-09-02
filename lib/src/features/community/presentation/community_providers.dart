// author:     Sebastian Diaz
// purpose:    Riverpod providers for Community (feed) + username validation.
// date:       2025-09-03
// -----------------------------------------------------------------------------------------

import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:application/src/app/app_providers.dart';
import '../data/remote/post_remote_ds.dart';
import '../data/post_repository_impl.dart';
import '../domain/repository/post_repository.dart';
import '../data/mapper/post_mapper.dart';
import '../data/remote/dto/post_detail_dto.dart';
import '../../community/data/remote/follow_remote_ds.dart';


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
class _NoChange { const _NoChange(); }

final feedControllerProvider = StateNotifierProvider<FeedController, FeedState>((ref) {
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

// ---------- Detail ----------
final postDetailProvider =
FutureProvider.family.autoDispose<PostDetailDto, String>((ref, postId) async {
  final ds = ref.watch(postRemoteDsProvider);
  final detail = await ds.fetchDetail(postId: postId);
  if (detail.comments.isNotEmpty) return detail;
  final extra = await ds.fetchCommentsForPost(postId: postId);
  return extra.isEmpty ? detail : detail.copyWithComments(extra);
});

// ---------- USERNAME TOGGLE (validate + know follow state + toggle) ----------

final followRemoteDsProvider = Provider<FollowRemoteDs>((ref) {
  final api = ref.watch(apiClientProvider);
  return FollowRemoteDs(api);
});

class FollowToggleState {
  final String query;
  final bool checking;          // currently resolving username / status
  final bool exists;            // username resolved to an id
  final int? userId;            // resolved id (null if unknown)
  final bool? isFollowing;      // null when unknown/invalid
  final Object? error;

  const FollowToggleState({
    required this.query,
    required this.checking,
    required this.exists,
    required this.userId,
    required this.isFollowing,
    this.error,
  });

  FollowToggleState copy({
    String? query,
    bool? checking,
    bool? exists,
    int? userId,
    bool? isFollowing,
    Object? error = const _NoErr(),
  }) {
    return FollowToggleState(
      query: query ?? this.query,
      checking: checking ?? this.checking,
      exists: exists ?? this.exists,
      userId: userId ?? this.userId,
      isFollowing: isFollowing ?? this.isFollowing,
      error: error is _NoErr ? this.error : error,
    );
  }

  static const empty = FollowToggleState(
    query: '',
    checking: false,
    exists: false,
    userId: null,
    isFollowing: null,
  );
}
class _NoErr { const _NoErr(); }

final followToggleControllerProvider =
StateNotifierProvider<FollowToggleController, FollowToggleState>((ref) {
  final ds = ref.watch(followRemoteDsProvider);
  return FollowToggleController(ds);
});

class FollowToggleController extends StateNotifier<FollowToggleState> {
  final FollowRemoteDs _ds;
  FollowToggleController(this._ds) : super(FollowToggleState.empty);

  Timer? _debounce;
  // simple sanity check; adjust to your username rules
  static final _pattern = RegExp(r'^[a-zA-Z0-9_.]{3,32}$');

  /// Called by the search TextField onChanged
  void setQuery(String q) {
    state = state.copy(query: q, checking: false, exists: false, userId: null, isFollowing: null, error: null);
    _debounce?.cancel();

    final trimmed = q.trim();
    if (trimmed.isEmpty || !_pattern.hasMatch(trimmed)) return;

    state = state.copy(checking: true);

    _debounce = Timer(const Duration(milliseconds: 350), () async {
      try {
        // 1) username -> id
        final id = await _ds.resolveUserId(trimmed);
        if (id == null) {
          state = state.copy(checking: false, exists: false, userId: null, isFollowing: null);
          return;
        }

        // 2) check follow status using the new boolean endpoint
        final following = await _ds.isFollowingById(id);
        state = state.copy(
          checking: false,
          exists: true,
          userId: id,
          isFollowing: following,
        );
      } catch (e) {
        state = state.copy(checking: false, exists: false, userId: null, isFollowing: null, error: e);
      }
    });
  }

  Future<void> toggle() async {
    final u = state.query.trim();
    if (!state.exists || u.isEmpty) return;

    if (state.isFollowing == true) {
      await _ds.unfollow(u);
      state = state.copy(isFollowing: false);
    } else {
      await _ds.follow(u);
      state = state.copy(isFollowing: true);
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}

