// author:     Sebastian Diaz
// purpose:    Simple form to create a community post (title, content, optional image).
// notes:      - No image URL field. User can pick from gallery or camera (optional).
//             - Avoids double picker ("already_active") with a guard.
//             - Shows a small preview and refreshes the feed on success.
// date:       2025-09-03
// -----------------------------------------------------------------------------------------

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../community_providers.dart';
import '../../data/remote/post_remote_ds.dart';

class CreatePostPage extends ConsumerStatefulWidget {
  const CreatePostPage({super.key});

  @override
  ConsumerState<CreatePostPage> createState() => _CreatePostPageState();
}

class _CreatePostPageState extends ConsumerState<CreatePostPage> {
  final _titleCtrl = TextEditingController();
  final _contentCtrl = TextEditingController();

  Uint8List? _pickedBytes;
  String? _pickedMime;
  bool _submitting = false;
  bool _picking = false; // prevents multiple pickers at once

  @override
  void dispose() {
    _titleCtrl.dispose();
    _contentCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickFrom(ImageSource source) async {
    if (_picking) return;
    setState(() => _picking = true);
    try {
      final picker = ImagePicker();
      final file = await picker.pickImage(source: source, imageQuality: 85);
      if (file == null) return;
      final bytes = await file.readAsBytes();
      setState(() {
        _pickedBytes = bytes;
        _pickedMime =
            file.mimeType ?? (file.path.endsWith('.png') ? 'image/png' : 'image/jpeg');
      });
    } on PlatformException catch (e) {
      // eg. already_active — ignore gracefully
      debugPrint('Image pick error: $e');
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  Future<void> _submit() async {
    final content = _contentCtrl.text.trim();
    if (content.isEmpty || _submitting) return;

    setState(() => _submitting = true);
    try {
      final ds = ref.read(postRemoteDsProvider);

      await ds.createPost(
        title: _titleCtrl.text.trim().isEmpty ? null : _titleCtrl.text.trim(),
        content: content,
        imageBytes: _pickedBytes,     // may be null → we do NOT send "image" at all
        imageMimeType: _pickedMime,
      );

      if (!mounted) return;
      Navigator.of(context).pop();
      ref.read(feedControllerProvider.notifier).loadFirstPage();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Failed to create post: $e')));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final preview = _pickedBytes;

    return Scaffold(
      appBar: AppBar(title: const Text('New Post')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _titleCtrl,
            decoration: const InputDecoration(
              labelText: 'Title (optional)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _contentCtrl,
            minLines: 3,
            maxLines: 8,
            decoration: const InputDecoration(
              labelText: 'What’s on your mind? (required)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),

          // pick image (optional)
          Row(
            children: [
              OutlinedButton.icon(
                onPressed: (_picking || _submitting) ? null : () => _pickFrom(ImageSource.gallery),
                icon: const Icon(Icons.photo_library),
                label: const Text('Gallery'),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: (_picking || _submitting) ? null : () => _pickFrom(ImageSource.camera),
                icon: const Icon(Icons.photo_camera),
                label: const Text('Camera'),
              ),
              const SizedBox(width: 8),
              if (preview != null) const Icon(Icons.check_circle, size: 18),
              if (preview != null) const SizedBox(width: 6),
              if (preview != null)
                Expanded(
                  child: Text(
                    'Selected: ${preview.lengthInBytes} bytes',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
          ),
          if (preview != null) ...[
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.memory(preview, height: 160, fit: BoxFit.cover),
            ),
          ],

          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: _submitting ? null : _submit,
            icon: const Icon(Icons.send),
            label: Text(_submitting ? 'Posting...' : 'Post'),
          ),
        ],
      ),
    );
  }
}
