// author:     Sebastian Diaz
// Purpose:    Post card UI using domain entities.
// Comments:   Opens detail sheet via showPostDetail(...) (Riverpod wrapper).
// Date:       02.09.2025
// -----------------------------------------------------------------------------------------

import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';

import '../../data/mapper/post_mapper.dart';
import 'post_detail_sheet.dart';
import 'package:application/src/app/app_config.dart';
import 'package:application/src/core/auth/token_store.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_client_extensions.dart';

class PostCard extends StatefulWidget {
  const PostCard({super.key, required this.item});
  final PostWithAuthor item;

  @override
  State<PostCard> createState() => _PostCardState();
}

class _PostCardState extends State<PostCard> {
  bool? _isFollowing;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loadFollowState();
  }

  Future<void> _loadFollowState() async {
    try {
      final api = await _buildApiClient();
      final path = '/community/posts/${widget.item.post.id}/follow';
      final res = await api.getJsonP(path);

      setState(() {
        _isFollowing = res['followed'] as bool? ?? false;
      });
    } catch (e, st) {
      debugPrint('Failed to load follow state: $e\n$st');
      setState(() {
        _isFollowing = false; // fallback
      });
    }
  }

  /// Builds a configured [ApiClient] with the bearer token
  Future<ApiClient> _buildApiClient() async {
    final token = await TokenStorePrefs().read();
    final api = ApiClient(baseUrl: AppConfig.i.baseUrl);
    if (token != null && token.isNotEmpty) {
      api.setBearer(token);
    }
    return api;
  }

  Future<void> _toggleFollow() async {
    if (_loading) return;
    setState(() => _loading = true);

    try {
      final newState = !(_isFollowing == true);
      final api = await _buildApiClient();

      final path = '/community/posts/${widget.item.post.id}/follow';
      await api.postJsonP(path, {'action': newState});

      setState(() => _isFollowing = newState);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(newState ? 'Followed post' : 'Unfollowed post'),
          duration: const Duration(seconds: 2),
        ),
      );
    } catch (e, st) {
      debugPrint('Failed to toggle follow: $e\n$st');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to toggle follow: $e')),
      );
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(12);

    return Card(
      elevation: 1,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: radius),
      child: InkWell(
        borderRadius: radius,
        onTap: () => showPostDetail(context, widget.item),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header: avatar + username + timestamp
              Row(
                children: [
                  _Avatar(src: widget.item.author.picture),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      widget.item.author.username.isEmpty
                          ? 'Unknown'
                          : widget.item.author.username,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    _fmt(widget.item.post.timestamp),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),

              const SizedBox(height: 12),

              if (widget.item.imageBytes != null ||
                  (widget.item.imageUrl != null &&
                      widget.item.imageUrl!.isNotEmpty))
                Hero(
                  tag: 'post-image-${widget.item.post.id}',
                  child: _PostImage(
                    bytes: widget.item.imageBytes,
                    url: widget.item.imageUrl,
                  ),
                ),

              const SizedBox(height: 8),

              if ((widget.item.post.title ?? '').isNotEmpty) ...[
                Text(widget.item.post.title!,
                    style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 6),
              ],

              if (widget.item.post.name.isNotEmpty)
                Text(widget.item.post.name,
                    style: Theme.of(context).textTheme.bodyMedium),

              const SizedBox(height: 10),

              // --- Follow Button ---
              Align(
                alignment: Alignment.centerRight,
                child: ElevatedButton.icon(
                  onPressed: _loading ? null : _toggleFollow,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _isFollowing == true
                        ? Colors.green.shade600
                        : Colors.grey.shade600,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  icon: _loading
                      ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                      : Icon(
                    _isFollowing == true ? Icons.check : Icons.add,
                    color: Colors.white,
                  ),
                  label: Text(
                    _isFollowing == true ? 'Following' : 'Follow',
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _fmt(DateTime? dt) {
    if (dt == null) return '';
    String two(int v) => v.toString().padLeft(2, '0');
    return '${dt.year}-${two(dt.month)}-${two(dt.day)} ${two(dt.hour)}:${two(dt.minute)}';
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.src});
  final String? src;

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: 18,
      backgroundColor: Theme.of(context).colorScheme.surfaceVariant,
      backgroundImage: _providerFromBase64OrUrl(src),
      child: (src == null || src!.isEmpty)
          ? const Icon(Icons.person, size: 18)
          : null,
    );
  }
}

ImageProvider? _providerFromBase64OrUrl(String? src) {
  if (src == null || src.isEmpty) return null;
  final s = src.trim();
  if (s.startsWith('http://') || s.startsWith('https://')) {
    return NetworkImage(s);
  }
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

class _PostImage extends StatelessWidget {
  const _PostImage({this.bytes, this.url});
  final Uint8List? bytes;
  final String? url;

  @override
  Widget build(BuildContext context) {
    final Widget imageWidget = (bytes != null)
        ? Image.memory(
      bytes!,
      fit: BoxFit.cover,
      gaplessPlayback: true,
      errorBuilder: (_, __, ___) => const _ImageFallback(),
    )
        : Image.network(
      url!,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => const _ImageFallback(),
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: AspectRatio(aspectRatio: 4 / 3, child: imageWidget),
    );
  }
}

class _ImageFallback extends StatelessWidget {
  const _ImageFallback();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Theme.of(context).colorScheme.surfaceVariant,
      alignment: Alignment.center,
      child: const Icon(Icons.broken_image, size: 28),
    );
  }
}
