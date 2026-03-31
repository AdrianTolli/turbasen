import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import '../../models/destination_model.dart';
import '../../services/firestore_service.dart';
import '../../services/storage_service.dart';
import 'map_picker_screen.dart';

class AdminDestinationFormScreen extends ConsumerStatefulWidget {
  final Destination? destination;

  const AdminDestinationFormScreen({super.key, this.destination});

  @override
  ConsumerState<AdminDestinationFormScreen> createState() =>
      _AdminDestinationFormScreenState();
}

class _AdminDestinationFormScreenState
    extends ConsumerState<AdminDestinationFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _latitudeController;
  late final TextEditingController _longitudeController;
  late final TextEditingController _elevationController;
  late final TextEditingController _tagController;
  File? _imageFile;
  bool _isLoading = false;
  List<String> _tags = [];

  bool get _isEditing => widget.destination != null;

  @override
  void initState() {
    super.initState();
    final dest = widget.destination;
    _nameController = TextEditingController(text: dest?.name ?? '');
    _descriptionController = TextEditingController(text: dest?.description ?? '');
    _latitudeController =
        TextEditingController(text: dest != null ? dest.latitude.toString() : '');
    _longitudeController =
        TextEditingController(text: dest != null ? dest.longitude.toString() : '');
    _elevationController =
        TextEditingController(text: dest != null ? dest.elevation.toString() : '');
    _tagController = TextEditingController();
    _tags = List<String>.from(dest?.tags ?? []);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _latitudeController.dispose();
    _longitudeController.dispose();
    _elevationController.dispose();
    _tagController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1200,
      maxHeight: 1200,
      imageQuality: 85,
    );
    if (picked != null) {
      setState(() => _imageFile = File(picked.path));
    }
  }

  Future<void> _selectOnMap() async {
    final result = await Navigator.of(context).push<Map<String, double>>(
      MaterialPageRoute(
        builder: (_) => MapPickerScreen(
          initialLatitude: double.tryParse(_latitudeController.text.trim()),
          initialLongitude: double.tryParse(_longitudeController.text.trim()),
        ),
      ),
    );

    if (result != null && mounted) {
      final lat = result['latitude']!;
      final lng = result['longitude']!;
      setState(() {
        _latitudeController.text = lat.toStringAsFixed(6);
        _longitudeController.text = lng.toStringAsFixed(6);
      });
      _fetchElevation(lat, lng);
    }
  }

  Future<void> _fetchElevation(double lat, double lng) async {
    try {
      final url = Uri.parse(
          'https://api.open-elevation.com/api/v1/lookup?locations=$lat,$lng');
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final elevation = data['results'][0]['elevation'];
        if (mounted) {
          setState(() {
            _elevationController.text = elevation.toStringAsFixed(0);
          });
        }
      }
    } catch (_) {
      // Silently fail — admin can enter elevation manually
    }
  }

  void _addTag() {
    final tag = _tagController.text.trim();
    if (tag.isNotEmpty && !_tags.contains(tag)) {
      setState(() {
        _tags.add(tag);
        _tagController.clear();
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    if (!_isEditing && _imageFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Velg et bilde')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      String imageUrl = widget.destination?.imageUrl ?? '';

      if (_imageFile != null) {
        imageUrl = await StorageService().uploadDestinationImage(_imageFile!);
      }

      final destination = Destination(
        id: widget.destination?.id ?? '',
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        latitude: double.parse(_latitudeController.text.trim()),
        longitude: double.parse(_longitudeController.text.trim()),
        elevation: double.parse(_elevationController.text.trim()),
        imageUrl: imageUrl,
        tags: _tags,
      );

      final firestoreService = FirestoreService();
      if (_isEditing) {
        await firestoreService.updateDestination(destination);
      } else {
        await firestoreService.createDestination(destination);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_isEditing ? 'Destinasjon oppdatert' : 'Destinasjon opprettet'),
            backgroundColor: Colors.green,
          ),
        );
        context.go('/admin');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Feil: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Rediger destinasjon' : 'Legg til destinasjon'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/admin'),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.check),
            onPressed: _isLoading ? null : _save,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Image picker
                    GestureDetector(
                      onTap: kIsWeb ? null : _pickImage,
                      child: Container(
                        height: 200,
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: _imageFile != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.file(
                                  _imageFile!,
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                ),
                              )
                            : widget.destination?.imageUrl.isNotEmpty == true
                                ? ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Image.network(
                                      widget.destination!.imageUrl,
                                      fit: BoxFit.cover,
                                      width: double.infinity,
                                    ),
                                  )
                                : const Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.add_photo_alternate,
                                          size: 48, color: Colors.grey),
                                      SizedBox(height: 8),
                                      Text('Trykk for \u00e5 velge bilde',
                                          style: TextStyle(color: Colors.grey)),
                                    ],
                                  ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Navn',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) =>
                          v == null || v.trim().isEmpty ? 'P\u00e5krevd' : null,
                    ),
                    const SizedBox(height: 16),

                    TextFormField(
                      controller: _descriptionController,
                      decoration: const InputDecoration(
                        labelText: 'Beskrivelse',
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 3,
                      validator: (v) =>
                          v == null || v.trim().isEmpty ? 'P\u00e5krevd' : null,
                    ),
                    const SizedBox(height: 16),

                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _latitudeController,
                            decoration: const InputDecoration(
                              labelText: 'Breddegrad',
                              border: OutlineInputBorder(),
                            ),
                            keyboardType: const TextInputType.numberWithOptions(
                                decimal: true, signed: true),
                            validator: (v) {
                              if (v == null || v.trim().isEmpty) return 'P\u00e5krevd';
                              if (double.tryParse(v.trim()) == null) return 'Ugyldig';
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: TextFormField(
                            controller: _longitudeController,
                            decoration: const InputDecoration(
                              labelText: 'Lengdegrad',
                              border: OutlineInputBorder(),
                            ),
                            keyboardType: const TextInputType.numberWithOptions(
                                decimal: true, signed: true),
                            validator: (v) {
                              if (v == null || v.trim().isEmpty) return 'P\u00e5krevd';
                              if (double.tryParse(v.trim()) == null) return 'Ugyldig';
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                    if (!kIsWeb) ...[
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: _isLoading ? null : _selectOnMap,
                        icon: const Icon(Icons.map),
                        label: const Text('Velg p\u00e5 kart'),
                      ),
                    ],
                    const SizedBox(height: 16),

                    TextFormField(
                      controller: _elevationController,
                      decoration: const InputDecoration(
                        labelText: 'H\u00f8yde (moh)',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: const TextInputType.numberWithOptions(
                          decimal: true),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) return 'P\u00e5krevd';
                        if (double.tryParse(v.trim()) == null) return 'Ugyldig';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Tags
                    const Text('Tagger',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w500)),
                    const SizedBox(height: 8),
                    if (_tags.isNotEmpty)
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: _tags
                            .map((tag) => Chip(
                                  label: Text(tag),
                                  onDeleted: () =>
                                      setState(() => _tags.remove(tag)),
                                ))
                            .toList(),
                      ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _tagController,
                            decoration: const InputDecoration(
                              hintText: 'f.eks. Fjell, Lett, Vann...',
                              border: OutlineInputBorder(),
                              contentPadding:
                                  EdgeInsets.symmetric(horizontal: 12),
                            ),
                            onFieldSubmitted: (_) => _addTag(),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          onPressed: _addTag,
                          icon:
                              const Icon(Icons.add_circle, color: Colors.green),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    ElevatedButton(
                      onPressed: _isLoading ? null : _save,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: Text(_isEditing ? 'Oppdater' : 'Opprett'),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
