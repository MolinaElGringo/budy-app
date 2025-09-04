import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
//import 'package:image_picker/image_picker.dart';

import 'package:application/src/core/auth/token_store.dart';
import 'package:application/src/features/garden/domain/repository/plant_repository.dart';
import 'package:application/src/features/garden/data/plant_repository_impl.dart';
import 'package:application/src/core/network/api_client.dart';
import 'package:application/src/app/app_config.dart';
import 'package:image_picker/image_picker.dart';

class AddPlantPage extends StatefulWidget {
  final PlantRepository repo;
  const AddPlantPage({super.key, required this.repo});

  @override
  State<AddPlantPage> createState() => _AddPlantPageState();
}

class _AddPlantPageState extends State<AddPlantPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _buddyController = TextEditingController();

  List<Map<String, dynamic>> _varieties = [];
  String? _selectedVarietyId;
  Uint8List? _imageBytes;

  bool _loadingVarieties = true;
  bool _submitting = false;

  // picked image + base64 for server (optional)
  Uint8List? _pickedBytes;
  String? _dataUrlForServer;

  // prevent multiple pickers
  bool _picking = false;

  // max size to avoid backend 413
  static const int _kMaxRawBytes = 200 * 1024;   // 200 KB
  static const int _kMaxB64Bytes = 270 * 1024;   // ~33% bigger

  Future<void> _pickImage() async {
    if (_picking) return;
    setState(() => _picking = true);
    try {
      final picker = ImagePicker();
      final file = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 70,
        maxWidth: 960,
        maxHeight: 960,
      );
      if (file == null) return;

      final bytes = await file.readAsBytes();
      _prepareDataUrlForServer(bytes);
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  void _prepareDataUrlForServer(Uint8List bytes) {
    final b64 = base64Encode(bytes);
    final rawOk = bytes.lengthInBytes <= _kMaxRawBytes;
    final b64Ok = b64.length <= _kMaxB64Bytes;

    setState(() {
      _pickedBytes = bytes;
      _dataUrlForServer = (rawOk && b64Ok) ? b64 : null;
    });
  }

  @override
  void initState() {
    super.initState();
    _loadVarieties();
  }

  Future<void> _loadVarieties() async {
    try {
      final list = await widget.repo.getVarieties();
      setState(() {
        _varieties = list;
        _loadingVarieties = false;
      });
    } catch (e) {
      setState(() => _loadingVarieties = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to load varieties: $e")),
      );
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _submitting = true);
    try {
      await widget.repo.addPlant(
        name: _nameController.text,
        varietyId: _selectedVarietyId,
        buddyId: _buddyController.text.isNotEmpty ? _buddyController.text : null,
        imageBytes: _dataUrlForServer != null
            ? base64Decode(_dataUrlForServer!)
            : null, // send only if valid
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Plant added successfully!")),
      );
      Navigator.of(context).pop(true);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to add plant: $e")),
      );
    } finally {
      setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add Plant")),
      body: _loadingVarieties
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Plant name
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: "Plant Name"),
                validator: (val) => val == null || val.isEmpty ? "Required" : null,
              ),
              const SizedBox(height: 16),

              // Variety dropdown
              DropdownButtonFormField<String>(
                value: _selectedVarietyId,
                items: [
                  const DropdownMenuItem<String>(
                    value: null,              // represents "no variety"
                    child: Text("None"),      // display text
                  ),
                  ..._varieties.map((v) => DropdownMenuItem<String>(
                    value: v['id'].toString(),
                    child: Text(v['name'] as String),
                  )),
                ],
                onChanged: (val) => setState(() => _selectedVarietyId = val),
                decoration: const InputDecoration(labelText: "Variety (optional)"),
                validator: (val) => null,  // optional, so no validation needed
              ),
              const SizedBox(height: 16),

              // Buddy ID
              TextFormField(
                controller: _buddyController,
                decoration: const InputDecoration(labelText: "Buddy ID (optional)"),
              ),
              const SizedBox(height: 16),

              // Image picker
              Column(
                children: [
                  GestureDetector(
                    onTap: _picking ? null : _pickImage,
                    child: _pickedBytes == null
                        ? Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.camera_alt, size: 40),
                    )
                        : ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.memory(
                        _pickedBytes!,
                        width: 120,
                        height: 120,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  if (_pickedBytes != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Text(
                        'Size: ${_pickedBytes!.lengthInBytes} bytes'
                            '${_dataUrlForServer == null ? " — too big, will not be uploaded" : ""}',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              const SizedBox(height: 32),

              // Submit button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _submitting ? null : _submit,
                  child: _submitting
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text("Add Plant"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
