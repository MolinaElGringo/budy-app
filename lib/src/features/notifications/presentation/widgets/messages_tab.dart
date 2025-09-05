// @author:     Sebastian Diaz
// Purpose:     Messages tab displaying notifications for post comments.
// Comments:    Each card shows post info, comment bubble, and action buttons.
// Date:        04.09.2025
// -----------------------------------------------------------------------------------------

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../notifications_providers.dart';
import 'message_tile.dart';
import '../../../../app/app_providers.dart';
import '../../../community/presentation/widgets/post_detail_sheet.dart';
import '../../../community/presentation/community_providers.dart';

class MessagesTab extends ConsumerStatefulWidget {
  const MessagesTab({super.key});
  @override
  ConsumerState<MessagesTab> createState() => _MessagesTabState();
}

class _MessagesTabState extends ConsumerState<MessagesTab> {
  int _page = 1;

  Future<void> _refresh() async {
    setState(() => _page = 1);
    ref.invalidate(messagesPageProvider(_page));
    ref.invalidate(unreadMessagesCountProvider);
  }

  Future<void> _toggleSeen(int id, bool currentlySeen) async {
    final repo = ref.read(notificationRepositoryProvider);
    if (currentlySeen) {
      await repo.markUnseen(id);
    } else {
      await repo.markSeen(id);
    }
    ref.invalidate(messagesPageProvider(_page));
    ref.invalidate(unreadMessagesCountProvider);
  }

  Future<void> _delete(int id) async {
    final repo = ref.read(notificationRepositoryProvider);
    await repo.deleteOne(id);
    ref.invalidate(messagesPageProvider(_page));
    ref.invalidate(unreadMessagesCountProvider);
  }

  /// Open the full post detail modal when clicking a notification
  void _openPost(int postId) async {
    final ds = ref.read(postRemoteDsProvider);
    final auth = ref.read(authRepositoryProvider);

    // Resolve current user id (null if not logged in)
    final me = await auth.currentUser();
    final currentUserId = me?.id;

    if (!mounted) return;

    await showPostDetailSheet(
      context,
      ds: ds,
      postId: postId.toString(),
      currentUserId: currentUserId,
    );
  }

  @override
  Widget build(BuildContext context) {
    final asyncPage = ref.watch(messagesPageProvider(_page));

    return RefreshIndicator(
      onRefresh: _refresh,
      child: asyncPage.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => _ErrorState(onRetry: _refresh),
        data: (page) {
          if (page.items.isEmpty) {
            return _EmptyState(
              title: 'No notifications',
              message: 'You will see comment notifications here.',
              onRetry: _refresh,
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
            itemBuilder: (context, i) {
              final m = page.items[i];
              return MessageTile(
                id: m.id,
                seen: m.seen,
                postTitle: m.postTitle ?? '(No title)',
                postCreator: m.postUser?.username ?? 'Unknown',
                date: m.timestamp,
                commenterName: m.commenterName,
                commenterPicture: m.commenterPicture,
                commentText: m.commentText,
                onSeen: () => _toggleSeen(m.id, m.seen),
                onDelete: () => _delete(m.id),
                onOpen: () => _openPost(m.postId),
              );
            },
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemCount: page.items.length,
          );
        },
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.onRetry});
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Text('Failed to load notifications.'),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh),
          label: const Text('Retry'),
        ),
      ]),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.title, required this.message, this.onRetry});
  final String title, message;
  final VoidCallback? onRetry;
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Icon(Icons.notifications_none, size: 48),
        const SizedBox(height: 12),
        Text(title, style: t.titleLarge, textAlign: TextAlign.center),
        const SizedBox(height: 6),
        Text(message, style: t.bodyMedium, textAlign: TextAlign.center),
        const SizedBox(height: 16),
        if (onRetry != null)
          OutlinedButton.icon(
            onPressed: onRetry!,
            icon: const Icon(Icons.refresh),
            label: const Text('Refresh'),
          ),
      ],
    );
  }
}
