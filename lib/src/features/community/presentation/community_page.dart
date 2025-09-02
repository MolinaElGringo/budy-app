// author:     Sebastian Diaz
// purpose:    Community with a top search bar (single toggle button Follow/Unfollow) + feed.
// notes:      The big button is enabled only when the username exists (server-validated).
//             When invalid/not found, it shows "-" and stays disabled.
// date:       2025-09-03
// -----------------------------------------------------------------------------------------

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:application/src/features/community/presentation/community_providers.dart';
import 'package:application/src/features/community/presentation/widgets/post_card.dart';
import 'package:application/src/features/community/presentation/widgets/create_post_page.dart';

class CommunityPage extends ConsumerStatefulWidget {
  const CommunityPage({super.key});

  @override
  ConsumerState<CommunityPage> createState() => _CommunityPageState();
}

class _CommunityPageState extends ConsumerState<CommunityPage> {
  final _controller = ScrollController();
  final _searchCtrl = TextEditingController();
  bool _working = false;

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
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _toggleFollow() async {
    if (_working) return;
    setState(() => _working = true);
    try {
      await ref.read(followToggleControllerProvider.notifier).toggle();
      if (!mounted) return;
      final s = ref.read(followToggleControllerProvider);
      final u = s.query.trim();
      final msg = (s.isFollowing == true) ? 'Followed @$u' : 'Unfollowed @$u';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Failed: $e')));
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final feed = ref.watch(feedControllerProvider);
    final name = ref.watch(followToggleControllerProvider);

    return RefreshIndicator(
      onRefresh: () => ref.read(feedControllerProvider.notifier).loadFirstPage(),
      child: CustomScrollView(
        controller: _controller,
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          // ---------- SEARCH + VALIDATION + SINGLE TOGGLE ----------
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _searchCtrl,
                      textInputAction: TextInputAction.search,
                      onChanged: (v) => ref
                          .read(followToggleControllerProvider.notifier)
                          .setQuery(v),
                      onSubmitted: (_) {
                        final s = ref.read(followToggleControllerProvider);
                        if (s.exists && !s.checking) _toggleFollow();
                      },
                      decoration: InputDecoration(
                        hintText: 'Enter exact username…',
                        border: const OutlineInputBorder(),
                        isDense: true,
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: name.checking
                            ? const Padding(
                          padding: EdgeInsets.all(10),
                          child: SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                            : (name.exists
                            ? const Icon(Icons.verified, color: Colors.green)
                            : null),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // ---- BIG SINGLE BUTTON ----
                  SizedBox(
                    height: 48,
                    child: FilledButton(
                      onPressed: (!name.exists || name.checking || _working)
                          ? null
                          : _toggleFollow,
                      child: Text(
                        !name.exists
                            ? '-' // neutral when invalid/not found
                            : (name.isFollowing == true ? 'Unfollow' : 'Follow'),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (!name.checking &&
              _searchCtrl.text.trim().isNotEmpty &&
              !name.exists)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 6),
                child: Text(
                  'User not found or invalid username.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
              ),
            ),

          // ---------- FEED ----------
          if (feed.error != null)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: MaterialBanner(
                  elevation: 0,
                  backgroundColor:
                  Theme.of(context).colorScheme.errorContainer,
                  content: Text(
                    'Failed to load feed. Pull to refresh.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => ref
                          .read(feedControllerProvider.notifier)
                          .loadFirstPage(),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            ),

          if (feed.items.isEmpty && !feed.isLoading)
            SliverToBoxAdapter(
              child: Padding(
                padding:
                const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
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
                      onPressed: () => ref
                          .read(feedControllerProvider.notifier)
                          .loadFirstPage(),
                      icon: const Icon(Icons.refresh),
                      label: const Text('Refresh'),
                    ),
                  ],
                ),
              ),
            ),

          if (feed.items.isNotEmpty)
            SliverPadding(
              padding: const EdgeInsets.only(top: 8),
              sliver: SliverList.builder(
                itemCount: feed.items.length,
                itemBuilder: (context, i) => PostCard(
                  key: ValueKey('post-${feed.items[i].post.id}'),
                  item: feed.items[i],
                ),
              ),
            ),

          // ---------- FOOTER ----------
          SliverToBoxAdapter(
            child: Column(
              children: [
                const SizedBox(height: 16),

                // 👇 Message sympa AVANT le bouton
                if (!feed.isLoading && feed.items.isNotEmpty) ...[
                  Text('You are all caught up 🌿',
                      style: Theme.of(context).textTheme.bodyMedium),
                  const SizedBox(height: 12),
                ],

                if (!feed.isLoading)
                  FilledButton.icon(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const CreatePostPage()),
                    ),
                    icon: const Icon(Icons.add_a_photo),
                    label: const Text('New Post'),
                  ),
                const SizedBox(height: 24),
                if (feed.isLoading) const CircularProgressIndicator(),
                if (!feed.isLoading && feed.hasMore)
                  TextButton(
                    onPressed: () => ref
                        .read(feedControllerProvider.notifier)
                        .loadMore(),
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
