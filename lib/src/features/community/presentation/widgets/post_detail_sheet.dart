// @author:     Sebastian Diaz
// Purpose:     Full post view in a bottom sheet (loads comments).
// Comments:    Uses top-level provider; adds spacing and comment counter.
// Date:        01.09.2025
// -----------------------------------------------------------------------------------------

import 'dart:convert';
import 'dart:typed_data';
import 'package:application/src/features/community/data/remote/dto/comment_dto.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/mapper/post_mapper.dart';
import '../../data/remote/dto/post_detail_dto.dart';
import '../community_providers.dart';

Future<void> showPostDetail(BuildContext context, PostWithAuthor item) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Theme.of(context).colorScheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (ctx) => ProviderScope(
      parent: ProviderScope.containerOf(context),
      child: _PostDetailSheet(item: item),
    ),
  );
}

class _PostDetailSheet extends ConsumerWidget {
  const _PostDetailSheet({required this.item});
  final PostWithAuthor item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncDetail = ref.watch(postDetailProvider(item.post.id.toString()));

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.9,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (_, controller) {
        return CustomScrollView(
          controller: controller,
          slivers: [
            SliverToBoxAdapter(child: _Header(item: item)),
            SliverToBoxAdapter(child: _ImageBlock(item: item, asyncDetail: asyncDetail)),
            SliverToBoxAdapter(child: _TextBlock(item: item, asyncDetail: asyncDetail)),
            const SliverToBoxAdapter(child: SizedBox(height: 8)),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: asyncDetail.when(
                  data: (d) => Text('Comments (${d.comments.length})',
                      style: Theme.of(context).textTheme.titleMedium),
                  loading: () => Text('Comments', style: Theme.of(context).textTheme.titleMedium),
                  error: (_, __) => Text('Comments', style: Theme.of(context).textTheme.titleMedium),
                ),
              ),
            ),

            asyncDetail.when(
              data: (detail) {
                if (detail.comments.isEmpty) {
                  return const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      child: Text('No comments yet.'),
                    ),
                  );
                }

                final total = detail.comments.length * 2 - 1;
                return SliverList(
                  delegate: SliverChildBuilderDelegate(
                        (context, index) {
                      if (index.isOdd) return const Divider(height: 1);
                      final i = index ~/ 2;
                      return _CommentTile(dto: detail.comments[i]);
                    },
                    childCount: total,
                  ),
                );
              },
              loading: () => const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(child: CircularProgressIndicator()),
                ),
              ),
              error: (e, st) => SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      const Icon(Icons.error_outline),
                      const SizedBox(height: 8),
                      Text('Failed to load comments.',
                          style: Theme.of(context).textTheme.bodyMedium),
                      const SizedBox(height: 8),
                      Text('$e', style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 16)),
          ],
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.item});
  final PostWithAuthor item;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      leading: CircleAvatar(
        radius: 18,
        backgroundImage: _providerFromBase64OrUrl(item.author.picture),
        child: (item.author.picture == null || item.author.picture!.isEmpty)
            ? const Icon(Icons.person, size: 18)
            : null,
      ),
      title: Text(item.author.username, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(_fmt(item.post.timestamp)),
    );
  }
}

class _ImageBlock extends StatelessWidget {
  const _ImageBlock({required this.item, required this.asyncDetail});
  final PostWithAuthor item;
  final AsyncValue<PostDetailDto> asyncDetail;

  @override
  Widget build(BuildContext context) {
    Uint8List? bytes = item.imageBytes;
    String? url = item.imageUrl;

    if (asyncDetail is AsyncData<PostDetailDto>) {
      final d = (asyncDetail as AsyncData<PostDetailDto>).value;
      bytes = d.imageBytes ?? bytes;
      url = d.imageUrl ?? url;
    }

    if (bytes == null && (url == null || url.isEmpty)) return const SizedBox.shrink();

    final Widget imageWidget =
    (bytes != null) ? Image.memory(bytes!, fit: BoxFit.cover) : Image.network(url!, fit: BoxFit.cover);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Hero(
        tag: 'post-image-${item.post.id}',
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: AspectRatio(aspectRatio: 4 / 3, child: imageWidget),
        ),
      ),
    );
  }
}

class _TextBlock extends StatelessWidget {
  const _TextBlock({required this.item, required this.asyncDetail});
  final PostWithAuthor item;
  final AsyncValue<PostDetailDto> asyncDetail;

  @override
  Widget build(BuildContext context) {
    String? title = item.post.title;
    String content = item.post.name;

    if (asyncDetail is AsyncData<PostDetailDto>) {
      final d = (asyncDetail as AsyncData<PostDetailDto>).value;
      title = d.title ?? title;
      if (d.content.isNotEmpty) content = d.content;
    }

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

class _CommentTile extends StatelessWidget {
  const _CommentTile({required this.dto});
  final CommentDto dto;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(
        radius: 16,
        backgroundImage: _providerFromBase64OrUrl(dto.user.picture),
        child: (dto.user.picture == null || dto.user.picture!.isEmpty)
            ? const Icon(Icons.person, size: 16)
            : null,
      ),
      title: Text(dto.user.username, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(dto.content),
      trailing: Text(_fmt(dto.createdAt), style: Theme.of(context).textTheme.bodySmall),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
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