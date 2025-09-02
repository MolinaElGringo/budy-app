// @author:     Sebastian Diaz
// Purpose:     Community feed page (Following only) with empty state and paginator.
// Comments:    Shows "Load more" if 'hasMore' is true even when total is unknown.
// Date:        01.09.2025
// -----------------------------------------------------------------------------------------

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:application/src/features/community/presentation/community_providers.dart';
import 'package:application/src/features/community/presentation/widgets/post_card.dart';

class CommunityPage extends ConsumerStatefulWidget {
  const CommunityPage({super.key});

  @override
  ConsumerState<CommunityPage> createState() => _CommunityPageState();
}

class _CommunityPageState extends ConsumerState<CommunityPage> {
  final _controller = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(feedControllerProvider.notifier).loadFirstPage();
    });
    _controller.addListener(() {
      if (_controller.position.pixels >=
          _controller.position.maxScrollExtent - 300) {
        ref.read(feedControllerProvider.notifier).loadMore();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(feedControllerProvider);

    return RefreshIndicator(
      onRefresh: () => ref.read(feedControllerProvider.notifier).loadFirstPage(),
      child: CustomScrollView(
        controller: _controller,
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          // Error banner (non bloquant)
          if (state.error != null)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: MaterialBanner(
                  elevation: 0,
                  backgroundColor: Theme.of(context).colorScheme.errorContainer,
                  content: Text(
                    'Failed to load feed. Pull to refresh.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => ref.read(feedControllerProvider.notifier).loadFirstPage(),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            ),

          // Empty state
          if (state.items.isEmpty && !state.isLoading)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
                child: Column(
                  children: [
                    const Icon(Icons.article_outlined, size: 36),
                    const SizedBox(height: 8),
                    Text(
                      'No posts from people you follow yet.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: () => ref.read(feedControllerProvider.notifier).loadFirstPage(),
                      icon: const Icon(Icons.refresh),
                      label: const Text('Refresh'),
                    ),
                  ],
                ),
              ),
            ),

          // Feed
          if (state.items.isNotEmpty)
            SliverPadding(
              padding: const EdgeInsets.only(top: 8),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                      (context, i) => PostCard(
                    key: ValueKey('post-${state.items[i].post.id}'),
                    item: state.items[i],
                  ),
                  childCount: state.items.length,
                ),
              ),
            ),

          // Footer
          SliverToBoxAdapter(
            child: Column(
              children: [
                const SizedBox(height: 16),
                if (!state.isLoading && state.items.isNotEmpty)
                  const Text('You are all caught up 🌿'),
                if (state.totalPages > 1) ...[
                  const SizedBox(height: 8),
                  _Paginator(
                    current: state.page,
                    total: state.totalPages,
                    onJump: (p) => ref.read(feedControllerProvider.notifier).jumpTo(p),
                  ),
                ],
                const SizedBox(height: 24),
                if (state.isLoading) const CircularProgressIndicator(),
                if (!state.isLoading && state.hasMore)
                  TextButton(
                    onPressed: () => ref.read(feedControllerProvider.notifier).loadMore(),
                    child: const Text('Load more'),
                  ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Paginator extends StatelessWidget {
  const _Paginator({
    required this.current,
    required this.total,
    required this.onJump,
  });

  final int current;
  final int total;
  final ValueChanged<int> onJump;

  @override
  Widget build(BuildContext context) {
    // Prev | current-1 | current | current+1 | Next
    final items = <Widget>[];

    void addBtn(String label, int? target, {bool enabled = true}) {
      items.add(
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: OutlinedButton(
            onPressed: (enabled && target != null) ? () => onJump(target) : null,
            child: Text(label),
          ),
        ),
      );
    }

    addBtn('‹ Prev', current > 1 ? current - 1 : null, enabled: current > 1);

    final start = (current - 1).clamp(1, total);
    final end = (current + 1).clamp(1, total);
    for (var p = start; p <= end; p++) {
      items.add(
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: ElevatedButton(
            onPressed: p == current ? null : () => onJump(p),
            child: Text('$p'),
          ),
        ),
      );
    }

    addBtn('Next ›', current < total ? current + 1 : null, enabled: current < total);

    return Wrap(alignment: WrapAlignment.center, children: items);
  }
}
