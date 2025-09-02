// author:     Sebastian Diaz
// Purpose:    Bottom sheet: post detail + comments + reply + composer.
// Comments:   Riverpod wrapper (showPostDetail) + ReplyBar.
// Date:       02.09.2025
// -----------------------------------------------------------------------------------------

import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/remote/dto/post_detail_dto.dart';
import '../../data/remote/dto/comment_dto.dart';
import '../../data/remote/post_remote_ds.dart';
import '../../data/mapper/post_mapper.dart';
import '../community_providers.dart';

/// Wrapper pour être appelé depuis PostCard sans passer manuellement le DS.
Future<void> showPostDetail(BuildContext context, PostWithAuthor item) async {
  final container = ProviderScope.containerOf(context);
  final ds = container.read(postRemoteDsProvider);
  return showPostDetailSheet(
    context,
    ds: ds,
    postId: item.post.id.toString(),
  );
}

/// Version autonome (si tu veux l’appeler directement).
Future<void> showPostDetailSheet(
    BuildContext context, {
      required PostRemoteDs ds,
      required String postId,
    }) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Theme.of(context).colorScheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (_) => _PostDetailSheet(ds: ds, postId: postId),
  );
}

class _PostDetailSheet extends StatefulWidget {
  const _PostDetailSheet({required this.ds, required this.postId});
  final PostRemoteDs ds;
  final String postId;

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
              child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator()));
        }
        if (_error != null) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                const Icon(Icons.error_outline),
                const SizedBox(height: 8),
                Text('Failed to load post.'),
                const SizedBox(height: 4),
                Text('$_error', style: Theme.of(context).textTheme.bodySmall),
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
                  SliverToBoxAdapter(child: _Header(d)),
                  SliverToBoxAdapter(child: _ImageBlock(d)),
                  SliverToBoxAdapter(child: _TextBlock(d)),
                  const SliverToBoxAdapter(child: SizedBox(height: 8)),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: Text('Comments (${d.comments.length})',
                          style: Theme.of(context).textTheme.titleMedium),
                    ),
                  ),
                  _CommentsList(
                    comments: d.comments,
                    onReply: (c) {
                      setState(() {
                        _replyToId = c.id;
                        _replyToName = c.user.username.isEmpty ? 'user' : c.user.username;
                      });
                      Future.delayed(const Duration(milliseconds: 100), () {
                        controller.animateTo(
                          controller.position.maxScrollExtent,
                          duration: const Duration(milliseconds: 200),
                          curve: Curves.easeOut,
                        );
                      });
                    },
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 16)),
                ],
              ),
            ),

            // Composer + Reply bar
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

class _Header extends StatelessWidget {
  const _Header(this.d);
  final PostDetailDto d;

  @override
  Widget build(BuildContext context) {
    final dt = d.createdAt;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      leading: CircleAvatar(
        radius: 18,
        backgroundImage: _providerFromBase64OrUrl(d.user.picture),
        child: (d.user.picture == null || d.user.picture!.isEmpty)
            ? const Icon(Icons.person, size: 18)
            : null,
      ),
      title: Text(d.user.username, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(_fmt(dt)),
    );
  }
}

class _ImageBlock extends StatelessWidget {
  const _ImageBlock(this.d);
  final PostDetailDto d;

  @override
  Widget build(BuildContext context) {
    final bytes = d.imageBytes;
    final url = d.imageUrl;

    if (bytes == null && (url == null || url.isEmpty)) {
      return const SizedBox.shrink();
    }

    final Widget imageWidget =
    (bytes != null) ? Image.memory(bytes, fit: BoxFit.cover) : Image.network(url!, fit: BoxFit.cover);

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
    final title = d.title;
    final content = d.content;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if ((title ?? '').isNotEmpty) ...[
            Text(title!, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 6),
          ],
          if (content.isNotEmpty)
            Text(content, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}

class _CommentsList extends StatelessWidget {
  const _CommentsList({required this.comments, required this.onReply});
  final List<CommentDto> comments;
  final void Function(CommentDto) onReply;

  @override
  Widget build(BuildContext context) {
    if (comments.isEmpty) {
      return const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Text('No comments yet.'),
        ),
      );
    }

    // Map id -> username pour retrouver le nom du parent facilement
    final parentNameById = <String, String>{};
    for (final c in comments) {
      parentNameById[c.id] = c.user.username;
    }

    final total = comments.length * 2 - 1;
    return SliverList(
      delegate: SliverChildBuilderDelegate(
            (context, index) {
          if (index.isOdd) return const Divider(height: 1);
          final i = index ~/ 2;
          final c = comments[i];

          final parentName = (c.responseId != null && c.responseId!.isNotEmpty)
              ? parentNameById[c.responseId!]
              : null;

          return ListTile(
            leading: CircleAvatar(
              radius: 16,
              backgroundImage: _providerFromBase64OrUrl(c.user.picture),
              child: (c.user.picture == null || c.user.picture!.isEmpty)
                  ? const Icon(Icons.person, size: 16)
                  : null,
            ),
            title: Row(
              children: [
                // Auteur à gauche
                Expanded(
                  child: Text(
                    c.user.username,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),

                // Si c'est une réponse, afficher d'abord "↪ parent"
                if (parentName != null) ...[
                  Text(
                    '↪ $parentName',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontStyle: FontStyle.italic,
                      color: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.color
                          ?.withOpacity(0.85),
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(width: 8),
                ],

                // Puis la date tout à droite
                Text(_fmt(c.createdAt), style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
            subtitle: Text(c.content.isEmpty ? '...' : c.content),
            trailing: IconButton(
              tooltip: 'Reply',
              icon: const Icon(Icons.reply),
              onPressed: () => onReply(c),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          );
        },
        childCount: total,
      ),
    );
  }
}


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

ImageProvider? _providerFromBase64OrUrl(String? src) {
  if (src == null || src.isEmpty) return null;
  final s = src.trim();
  if (s.startsWith('http://') || s.startsWith('https://')) return NetworkImage(s);
  try {
    final comma = s.indexOf(',');
    final hasHeader = comma >= 0 && s.substring(0, comma).contains('base64');
    final b64 = hasHeader ? s.substring(comma + 1) : s;
    final bytes = base64Decode(b64);
    return MemoryImage(bytes);
  } catch (_) {
    return null;
  }
}

String _fmt(DateTime? dt) {
  if (dt == null) return '';
  String two(int v) => v.toString().padLeft(2, '0');
  return '${dt.year}-${two(dt.month)}-${two(dt.day)} ${two(dt.hour)}:${two(dt.minute)}';
}
