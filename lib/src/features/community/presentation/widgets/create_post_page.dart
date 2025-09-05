// author:     Sebastian Diaz
// purpose:    Simple form to create a community post (title, content, optional image).
// notes:      - User can pick from gallery or camera (optional). No separate URL field.
//             - Prevents double picker ("already_active") with a guard.
//             - Shows a small preview.
//             - Optional "Plant" combo fed by GET /plants/lightList (disabled if empty).
//             - Avoids 413: compress+resize and only send image if under strict caps (data URL).
//             - Refreshes the feed on success.
// date:       2025-09-03
// -----------------------------------------------------------------------------------------

import 'dart:convert';
import 'dart:typed_data';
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

  // --- picked image (local preview) + data URL for server (optional) ---
  Uint8List? _pickedBytes;
  String? _pickedMime;            // e.g. image/jpeg
  String? _dataUrlForServer;      // null if too large; we won't send an image

  // Prevent multiple pickers running at once
  bool _picking = false;

  // Stricter caps to avoid 413 on the backend
  static const int _kMaxRawBytes = 100 * 1024;   // ~100 KB raw bytes
  static const int _kMaxB64Bytes = 135 * 1024;   // ~100 KB * 4/3 + small header

  // --- plant combo (from /plants/lightList) ---
  bool _loadingPlants = false;
  Object? _plantsError;
  List<PlantRefDto> _plants = const [];
  PlantRefDto? _selectedPlant; // null = "None"

  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _loadPlants(); // pre-load so combo is ready (disabled if empty)
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _contentCtrl.dispose();
    super.dispose();
  }

  // ---------------- image helpers ----------------

  Future<void> _pickFrom(ImageSource src) async {
    if (_picking) return;
    setState(() => _picking = true);
    try {
      final picker = ImagePicker();
      // More conservative compression/resizing to stay < backend limit
      final file = await picker.pickImage(
        source: src,
        imageQuality: 60,   // lower = smaller
        maxWidth: 960,      // downscale to keep payload small
        maxHeight: 960,
      );
      if (file == null) return;

      final bytes = await file.readAsBytes();
      final mime = file.mimeType ??
          (file.name.toLowerCase().endsWith('.png') ? 'image/png' : 'image/jpeg');

      setState(() {
        _pickedBytes = bytes;
        _pickedMime = mime;
      });

      _prepareDataUrlForServer(bytes, mime);
    } on PlatformException catch (e) {
      // e.g. already_active if user taps twice fast; ignore gracefully
      debugPrint('Image pick error: $e');
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  void _prepareDataUrlForServer(Uint8List bytes, String mime) {
    // base64 is ~33% bigger; we enforce both raw and base64 caps
    final b64 = base64Encode(bytes);
    final dataUrl = 'data:$mime;base64,$b64';
    final rawOk = bytes.lengthInBytes <= _kMaxRawBytes;
    final b64Ok = b64.length <= _kMaxB64Bytes;

    setState(() {
      _dataUrlForServer = (rawOk && b64Ok) ? dataUrl : null; // too big → don't send
    });
  }

  // ---------------- plants helpers ----------------

  Future<void> _loadPlants() async {
    setState(() {
      _loadingPlants = true;
      _plantsError = null;
    });
    try {
      final ds = ref.read(postRemoteDsProvider);
      final list = await ds.fetchMyPlantsLight(); // GET /plants/lightList
      if (!mounted) return;
      setState(() {
        _plants = list;
        _selectedPlant = null; // default to None (explicit)
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _plantsError = e);
    } finally {
      if (mounted) setState(() => _loadingPlants = false);
    }
  }

  // ---------------- submit ----------------

  Future<void> _submit() async {
    final content = _contentCtrl.text.trim();
    final title = _titleCtrl.text.trim();
    if (content.isEmpty || _submitting) {
      if (content.isEmpty) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Content is required')));
      }
      return;
    }

    setState(() => _submitting = true);
    try {
      final ds = ref.read(postRemoteDsProvider);

      await ds.createPost(
        title: title.isEmpty ? null : title,
        content: content,
        imageDataUrl: _dataUrlForServer,    // null if too big → avoids 413
        plantId: _selectedPlant?.id,        // null = not linked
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

  // ---------------- UI ----------------

  @override
  Widget build(BuildContext context) {
    final preview = _pickedBytes;
    final canSubmit = _titleCtrl.text.trim().isNotEmpty && !_submitting;

    return Scaffold(
      appBar: AppBar(title: const Text('New Post')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Title (mandatory)
          TextField(
            controller: _titleCtrl,
            decoration: const InputDecoration(
              labelText: 'Title (mandatory)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),

          // Content (optional)
          TextField(
            controller: _contentCtrl,
            minLines: 3,
            maxLines: 8,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              labelText: 'What’s on your mind? (optional)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),

          // Image pickers (optional)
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
                icon: const Icon(Icons.camera_alt),
                label: const Text('Camera'),
              ),
              const SizedBox(width: 8),
              if (preview != null)
                Expanded(
                  child: Text(
                    // Show raw size + whether it will be posted
                    'Selected: ${preview.lengthInBytes} bytes'
                        '${_dataUrlForServer == null ? " — too large (will post without image)" : " — will send"}',
                    maxLines: 2,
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

          const SizedBox(height: 16),

          // Plant combo (disabled if empty). Includes explicit "None".
          InputDecorator(
            decoration: const InputDecoration(
              labelText: 'Plant (optional)',
              border: OutlineInputBorder(),
              isDense: true,
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<PlantRefDto?>(
                isExpanded: true,
                value: _selectedPlant,                 // null = None
                hint: _loadingPlants
                    ? const Text('Loading plants…')
                    : (_plantsError != null
                    ? const Text('Failed to load plants')
                    : const Text('Choose a plant (or None)')),
                items: <DropdownMenuItem<PlantRefDto?>>[
                  const DropdownMenuItem<PlantRefDto?>(
                    value: null,
                    child: Text('None'),
                  ),
                  ..._plants.map(
                        (p) => DropdownMenuItem<PlantRefDto?>(
                      value: p,
                      child: Text(p.name), // name only
                    ),
                  ),
                ],
                onChanged: _plants.isEmpty ? null : (v) => setState(() => _selectedPlant = v),
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Submit
          FilledButton.icon(
            onPressed: canSubmit ? _submit : null,
            icon: const Icon(Icons.send),
            label: Text(_submitting ? 'Posting…' : 'Post'),
          ),
        ],
      ),
    );
  }
}
