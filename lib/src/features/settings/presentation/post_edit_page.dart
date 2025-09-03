// @author:     Sebastian Diaz
// Purpose:     Page to edit an existing community post (title, content, image).
// Comments:    Allows updating/removing image. Handles base64 or URL image.
// Date:        03.09.2025
// -----------------------------------------------------------------------------------------

import 'dart:io';
import 'dart:convert';
import 'dart:typed_data';

import 'package:application/src/core/network/api_client_extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../app/app_providers.dart';
import '../../../app/navigation/navigation_service.dart';

class PostEditPage extends ConsumerStatefulWidget {
  final Map<String, dynamic> post;

  const PostEditPage({super.key, required this.post});

  @override
  ConsumerState<PostEditPage> createState() => _PostEditPageState();
}

class _PostEditPageState extends ConsumerState<PostEditPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleCtrl;
  late TextEditingController _contentCtrl;

  File? _imageFile; // new image
  bool _removeImage = false;
  bool _loading = false;
  String? _currentImage; // track current image for UI

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.post["title"] ?? "");
    _contentCtrl = TextEditingController(text: widget.post["content"] ?? "");
    _currentImage = widget.post["image"]; // keep track of initial image
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _contentCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() {
        _imageFile = File(picked.path);
        _removeImage = false;
        _currentImage = null; // replace preview with picked file
      });
    }
  }

  /// Helper: decode base64 string or load network image
  Widget _buildImage(String? image) {
    if (image == null || image.isEmpty) {
      return const Icon(Icons.image_not_supported, size: 48);
    }

    // Cas URL classique
    if (image.startsWith("http")) {
      return Image.network(image, fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => const Icon(Icons.broken_image));
    }

    // Cas base64
    try {
      final clean = image.contains(',') ? image.split(',').last : image;
      final Uint8List bytes = base64Decode(clean);
      return Image.memory(bytes,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => const Icon(Icons.broken_image));
    } catch (_) {
      return const Icon(Icons.broken_image);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);
    final api = ref.read(apiClientProvider);

    try {
      final body = {
        "title": _titleCtrl.text.trim(),
        "content": _contentCtrl.text.trim(),
        "image": _removeImage
            ? null
            : (_imageFile != null ? "placeholder" : widget.post["image"]),
        "plant_id": widget.post["plant_id"],
      };

      await api.postJsonP("/community/posts/${widget.post["id"]}", body);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Post updated successfully")),
        );
        await NavigationService.maybePop(true); // back to settings with refresh
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error saving post: $e")),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Edit Post")),
      body: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: ListView(
                  children: [
                    // Title
                    TextFormField(
                      controller: _titleCtrl,
                      decoration: const InputDecoration(labelText: "Title"),
                      validator: (v) =>
                      (v == null || v.trim().isEmpty) ? "Required" : null,
                    ),
                    const SizedBox(height: 12),

                    // Content
                    TextFormField(
                      controller: _contentCtrl,
                      decoration: const InputDecoration(labelText: "Content"),
                      maxLines: 3,
                    ),
                    const SizedBox(height: 12),

                    // Image preview + actions
                    if (_imageFile != null || _currentImage != null)
                      Column(
                        children: [
                          AspectRatio(
                            aspectRatio: 16 / 9,
                            child: _imageFile != null
                                ? Image.file(_imageFile!, fit: BoxFit.cover)
                                : _buildImage(_currentImage),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              TextButton.icon(
                                onPressed: () => setState(() {
                                  _imageFile = null;
                                  _removeImage = true;
                                  _currentImage = null; // remove preview
                                }),
                                icon: const Icon(Icons.delete,
                                    color: Colors.red),
                                label: const Text("Remove Image",
                                    style: TextStyle(color: Colors.red)),
                              ),
                            ],
                          ),
                        ],
                      ),

                    // Add/Change image
                    TextButton.icon(
                      onPressed: _pickImage,
                      icon: const Icon(Icons.image),
                      label: const Text("Add / Change Image"),
                    ),

                    const SizedBox(height: 20),

                    // Save
                    ElevatedButton.icon(
                      onPressed: _loading ? null : _save,
                      icon: _loading
                          ? const SizedBox(
                        height: 16,
                        width: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                          : const Icon(Icons.save),
                      label: const Text("Save"),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Footer
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: const [
                Text("Version 1.0.0",
                    style: TextStyle(fontSize: 12, color: Colors.grey)),
                SizedBox(height: 4),
                Text("Created by Team Budy",
                    style: TextStyle(fontSize: 12, color: Colors.grey)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
