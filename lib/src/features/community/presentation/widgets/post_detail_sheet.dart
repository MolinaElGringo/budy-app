// author:     Sebastian Diaz
// Purpose:    Bottom sheet: post detail + comments + reply + composer.
// Comments:   Preserves original API (showPostDetail(context, item)).
//             Fetches currentUserId via AuthRepository; shows reply arrow, timestamps;
//             edit/delete only for own comments; handles deleted/null user.
// Date:       04.09.2025
// -----------------------------------------------------------------------------------------

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/remote/dto/post_detail_dto.dart';
import '../../data/remote/dto/comment_dto.dart';
import '../../data/remote/post_remote_ds.dart';
import '../../data/mapper/post_mapper.dart';
import '../community_providers.dart';
import '../../../garden/presentation/plant_page.dart';
import 'package:application/src/app/app_providers.dart'; // for authRepositoryProvider

// ---- Public wrappers ---------------------------------------------------------

/// Original wrapper kept intact for PostCard.
/// It resolves the current user id via AuthRepository before opening the sheet.
Future<void> showPostDetail(BuildContext context, PostWithAuthor item) async {
  final container = ProviderScope.containerOf(context);

  final ds = container.read(postRemoteDsProvider);
  final auth = container.read(authRepositoryProvider);

  // Resolve current user id (null if not logged in / token missing)
  final me = await auth.currentUser();
  final currentUserId = me?.id; // int?

  return showPostDetailSheet(
    context,
    ds: ds,
    postId: item.post.id.toString(),
    currentUserId: currentUserId,
  );
}

/// Standalone version (if you want to call it directly).
Future<void> showPostDetailSheet(
    BuildContext context, {
      required PostRemoteDs ds,
      required String postId,
      int? currentUserId, // optional for compatibility
    }) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Theme.of(context).colorScheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (_) => _PostDetailSheet(
      ds: ds,
      postId: postId,
      currentUserId: currentUserId,
    ),
  );
}

// ---- Sheet -------------------------------------------------------------------

class _PostDetailSheet extends StatefulWidget {
  const _PostDetailSheet({
    required this.ds,
    required this.postId,
    required this.currentUserId,
  });
  final PostRemoteDs ds;
  final String postId;
  final int? currentUserId; // nullable => edit/delete hidden if unknown

  @override
  State<_PostDetailSheet> createState() => _PostDetailSheetState();
}

class _PostDetailSheetState extends State<_PostDetailSheet> {
  PostDetailDto? _detail;
  bool _loading = true;
  Object? _error;

  final _textCtrl = TextEditingController();
  String? _replyToId;
  String? _replyToName;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _textCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final d = await widget.ds.fetchDetail(postId: widget.postId);
      setState(() => _detail = d);
    } catch (e) {
      setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _submit() async {
    final text = _textCtrl.text.trim();
    if (text.isEmpty || _submitting) return;
    setState(() => _submitting = true);
    try {
      await widget.ds.createComment(
        postId: widget.postId,
        text: text,
        responseId: _replyToId,
      );
      _textCtrl.clear();
      setState(() {
        _replyToId = null;
        _replyToName = null;
      });
      await _load();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to post comment: $e')),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _editComment(CommentDto c) async {
    final ctrl = TextEditingController(text: c.content);
    final newText = await showDialog<String>(
      context: context,
      useRootNavigator: true,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit comment'),
        content: TextField(controller: ctrl, maxLines: 5),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx, rootNavigator: true).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx, rootNavigator: true).pop(ctrl.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (newText == null || newText.isEmpty) return;

    try {
      await widget.ds.updateComment(
        postId: widget.postId,
        commentId: c.id,
        text: newText,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Comment updated')),
        );
      }
      await _load();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to edit comment: $e')),
      );
    }
  }

  Future<void> _deleteComment(CommentDto c) async {
    final confirm = await showDialog<bool>(
      context: context,
      useRootNavigator: true,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete comment?'),
        content: const Text('This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx, rootNavigator: true).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx, rootNavigator: true).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    try {
      await widget.ds.deleteComment(postId: widget.postId, commentId: c.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Comment deleted')),
        );
      }
      await _load();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to delete comment: $e')),
      );
    }
  }

  /// Navigate to PlantPage
  void _openPlant(BuildContext context, String plantId) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PlantPage(plantId: plantId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.9,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (_, controller) {
        if (_loading) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: CircularProgressIndicator(),
            ),
          );
        }
        if (_error != null) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                const Icon(Icons.error_outline),
                const SizedBox(height: 8),
                const Text('Failed to load post.'),
              ],
            ),
          );
        }
        final d = _detail!;
        return Column(
          children: [
            Expanded(
              child: CustomScrollView(
                controller: controller,
                slivers: [
                  SliverToBoxAdapter(
                    child: _Header(
                      d,
                      onOpenPlant: (plantId) => _openPlant(context, plantId),
                    ),
                  ),
                  SliverToBoxAdapter(child: _ImageBlock(d)),
                  SliverToBoxAdapter(child: _TextBlock(d)),
                  const SliverToBoxAdapter(child: SizedBox(height: 8)),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: Text(
                        'Comments (${d.comments.length})',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                  ),
                  _CommentsList(
                    comments: d.comments,
                    currentUserId: widget.currentUserId,
                    onReply: (c) {
                      setState(() {
                        _replyToId = c.id;
                        _replyToName = (c.user == null || c.user!.username.isEmpty)
                            ? 'user'
                            : c.user!.username;
                      });
                    },
                    onEdit: _editComment,
                    onDelete: _deleteComment,
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 16)),
                ],
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
                child: Column(
                  children: [
                    if (_replyToId != null)
                      _ReplyBar(
                        name: _replyToName ?? 'user',
                        onClear: () => setState(() {
                          _replyToId = null;
                          _replyToName = null;
                        }),
                      ),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _textCtrl,
                            minLines: 1,
                            maxLines: 5,
                            decoration: const InputDecoration(
                              hintText: 'Write a comment...',
                              isDense: true,
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        FilledButton.icon(
                          onPressed: _submitting ? null : _submit,
                          icon: const Icon(Icons.send),
                          label: Text(_submitting ? 'Sending' : 'Send'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

// ---- Header / Image / Text blocks --------------------------------------------

class _Header extends StatelessWidget {
  const _Header(this.d, {required this.onOpenPlant});
  final PostDetailDto d;
  final void Function(String plantId) onOpenPlant;

  @override
  Widget build(BuildContext context) {
    final dt = d.createdAt;
    final username = (d.user == null || d.user!.username.isEmpty)
        ? 'Missing user'
        : d.user!.username;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          leading: CircleAvatar(
            radius: 18,
            backgroundImage: _providerFromBase64OrUrl(d.user?.picture),
            child: (d.user?.picture == null || d.user!.picture!.isEmpty)
                ? const Icon(Icons.person, size: 18)
                : null,
          ),
          title: Text(username, maxLines: 1, overflow: TextOverflow.ellipsis),
          subtitle: Text(_fmt(dt)),
        ),
        if (d.plantId != null && d.plantId!.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(left: 16, right: 16, bottom: 8),
            child: ElevatedButton.icon(
              onPressed: () => onOpenPlant(d.plantId!),
              icon: const Icon(Icons.local_florist),
              label: const Text('View Plant'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(40),
              ),
            ),
          ),
      ],
    );
  }
}

class _ImageBlock extends StatelessWidget {
  const _ImageBlock(this.d);
  final PostDetailDto d;

  @override
  Widget build(BuildContext context) {
    if (d.imageBytes == null && (d.imageUrl == null || d.imageUrl!.isEmpty)) {
      return const SizedBox.shrink();
    }
    final Widget imageWidget = (d.imageBytes != null)
        ? Image.memory(d.imageBytes!, fit: BoxFit.cover)
        : Image.network(d.imageUrl!, fit: BoxFit.cover);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: AspectRatio(aspectRatio: 4 / 3, child: imageWidget),
      ),
    );
  }
}

class _TextBlock extends StatelessWidget {
  const _TextBlock(this.d);
  final PostDetailDto d;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if ((d.title ?? '').isNotEmpty) ...[
            Text(d.title!, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 6),
          ],
          if (d.content.isNotEmpty)
            Text(d.content, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}

// ---- Comments list ------------------------------------------------------------

class _CommentsList extends StatelessWidget {
  const _CommentsList({
    required this.comments,
    required this.currentUserId,
    required this.onReply,
    required this.onEdit,
    required this.onDelete,
  });

  final List<CommentDto> comments;
  final int? currentUserId;
  final void Function(CommentDto) onReply;
  final void Function(CommentDto) onEdit;
  final void Function(CommentDto) onDelete;

  @override
  Widget build(BuildContext context) {
    if (comments.isEmpty) {
      return const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text('No comments yet.'),
        ),
      );
    }

    final parentNameById = <String, String>{};
    for (final c in comments) {
      final name = (c.user == null || c.user!.username.isEmpty)
          ? 'Missing user'
          : c.user!.username;
      parentNameById[c.id] = name;
    }

    final total = comments.length * 2 - 1;
    final selfId = currentUserId?.toString();

    return SliverList(
      delegate: SliverChildBuilderDelegate(
            (context, index) {
          if (index.isOdd) return const Divider(height: 1);
          final c = comments[index ~/ 2];

          final isDeleted = c.deleted;
          final username =
          (c.user == null || c.user!.username.isEmpty) ? 'Missing user' : c.user!.username;

          final parentName = (c.responseId != null && parentNameById[c.responseId!] != null)
              ? parentNameById[c.responseId!]
              : null;

          return ListTile(
            leading: CircleAvatar(
              radius: 16,
              backgroundImage: _providerFromBase64OrUrl(c.user?.picture),
              child: (c.user?.picture == null || c.user!.picture!.isEmpty)
                  ? const Icon(Icons.person, size: 16)
                  : null,
            ),
            title: Row(
              children: [
                Expanded(
                  child: Text(username, maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
                if (parentName != null) ...[
                  const SizedBox(width: 4),
                  Text(
                    '↪ $parentName',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontStyle: FontStyle.italic,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                const SizedBox(width: 8),
                Text(_fmt(c.createdAt), style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
            subtitle: Text(isDeleted ? 'Content deleted' : c.content),
            trailing: isDeleted
                ? null
                : PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'reply') onReply(c);
                if (value == 'edit') onEdit(c);
                if (value == 'delete') onDelete(c);
              },
              itemBuilder: (_) {
                final items = <PopupMenuEntry<String>>[
                  const PopupMenuItem(value: 'reply', child: Text('Reply')),
                ];
                if (selfId != null && c.user?.id == selfId) {
                  items.addAll(const [
                    PopupMenuItem(value: 'edit', child: Text('Edit')),
                    PopupMenuItem(value: 'delete', child: Text('Delete')),
                  ]);
                }
                return items;
              },
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          );
        },
        childCount: total,
      ),
    );
  }
}

// ---- Reply bar ----------------------------------------------------------------

class _ReplyBar extends StatelessWidget {
  const _ReplyBar({required this.name, required this.onClear});
  final String name;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceVariant,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Text('Replying to $name'),
          const Spacer(),
          IconButton(
            tooltip: 'Cancel reply',
            onPressed: onClear,
            icon: const Icon(Icons.close),
          ),
        ],
      ),
    );
  }
}

// ---- Utils -------------------------------------------------------------------

ImageProvider? _providerFromBase64OrUrl(String? src) {
  if (src == null || src.isEmpty) return null;
  try {
    if (src.startsWith('http')) return NetworkImage(src);
    final comma = src.indexOf(',');
    final b64 = comma >= 0 ? src.substring(comma + 1) : src;
    return MemoryImage(base64Decode(b64));
  } catch (_) {
    return null;
  }
}

String _fmt(DateTime? dt) {
  if (dt == null) return '';
  String two(int v) => v.toString().padLeft(2, '0');
  return '${dt.year}-${two(dt.month)}-${two(dt.day)} ${two(dt.hour)}:${two(dt.minute)}';
}

