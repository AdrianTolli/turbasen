import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gal/gal.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../../models/checkin_model.dart';
import '../../models/destination_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/destination_provider.dart';
import '../../services/storage_service.dart';

class CheckinDialog extends ConsumerStatefulWidget {
  final Destination destination;

  const CheckinDialog({super.key, required this.destination});

  @override
  ConsumerState<CheckinDialog> createState() => _CheckinDialogState();
}

class _CheckinDialogState extends ConsumerState<CheckinDialog> {
  File? _imageFile;
  bool _isLoading = false;
  String? _error;
  String? _previousImageUrl;
  bool _loadingPrevious = true;
  bool _savingPrevious = false;

  @override
  void initState() {
    super.initState();
    _loadPreviousImage();
  }

  Future<void> _loadPreviousImage() async {
    final authState = ref.read(authStateProvider).value;
    if (authState == null) {
      setState(() => _loadingPrevious = false);
      return;
    }
    final firestoreService = ref.read(firestoreServiceProvider);
    final url = await firestoreService.getLatestCheckinImage(
      authState.uid,
      widget.destination.id,
    );
    if (mounted) {
      setState(() {
        _previousImageUrl = url;
        _loadingPrevious = false;
      });
    }
  }

  Future<void> _savePreviousImage() async {
    if (_previousImageUrl == null) return;
    setState(() => _savingPrevious = true);
    try {
      final response = await http.get(Uri.parse(_previousImageUrl!));
      if (response.statusCode == 200) {
        final tempDir = await getTemporaryDirectory();
        final file = File(
            '${tempDir.path}/turbasen_${widget.destination.id}.jpg');
        await file.writeAsBytes(response.bodyBytes);
        await Gal.putImage(file.path);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Bilde lagret i galleri'),
              backgroundColor: Colors.green,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Kunne ikke lagre bilde: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _savingPrevious = false);
    }
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 1200,
      maxHeight: 1200,
      imageQuality: 85,
    );
    if (picked != null) {
      setState(() => _imageFile = File(picked.path));
    }
  }

  Future<void> _pickFromGallery() async {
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

  Future<void> _submitCheckin() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final authState = ref.read(authStateProvider).value;
      if (authState == null) throw Exception('Not signed in');

      final user = ref.read(currentUserProvider).value;
      final firestoreService = ref.read(firestoreServiceProvider);

      // Check if already checked in today
      final alreadyCheckedIn = await firestoreService.hasCheckedInToday(
        authState.uid,
        widget.destination.id,
      );
      if (alreadyCheckedIn) {
        setState(() {
          _error = 'Du har allerede sjekket inn her i dag';
          _isLoading = false;
        });
        return;
      }

      // Upload image if provided (overwrites previous for this destination)
      String? imageUrl;
      if (_imageFile != null) {
        final storageService = StorageService();
        imageUrl = await storageService.uploadCheckinImage(
          userId: authState.uid,
          destinationId: widget.destination.id,
          imageFile: _imageFile!,
        );

        // Update all previous check-in entries with the new image URL
        await firestoreService.updateCheckinImageUrls(
          authState.uid,
          widget.destination.id,
          imageUrl,
        );
      }

      // Create check-in
      final checkin = CheckIn(
        id: '',
        userId: authState.uid,
        destinationId: widget.destination.id,
        userName: user?.displayName ?? authState.displayName ?? 'Anonym',
        userPhotoUrl: user?.photoUrl ?? authState.photoURL,
        imageUrl: imageUrl ?? '',
        timestamp: DateTime.now(),
      );

      await firestoreService.createCheckin(checkin);

      await firestoreService.incrementLeaderboard(
        destinationId: widget.destination.id,
        userId: authState.uid,
        userName: checkin.userName,
        userPhotoUrl: checkin.userPhotoUrl,
        hidden: user?.hideOnLeaderboards ?? false,
      );

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Innsjekking vellykket!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _error = 'Innsjekking feilet: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Sjekk inn p\u00e5 ${widget.destination.name}'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Previous image section
            if (_loadingPrevious)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: CircularProgressIndicator(),
              )
            else if (_previousImageUrl != null && _imageFile == null) ...[
              const Text(
                'Ditt forrige bilde:',
                style: TextStyle(fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: CachedNetworkImage(
                  imageUrl: _previousImageUrl!,
                  height: 120,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  placeholder: (_, __) => Container(
                    height: 120,
                    color: Colors.grey[300],
                    child: const Center(child: CircularProgressIndicator()),
                  ),
                ),
              ),
              const SizedBox(height: 4),
              TextButton.icon(
                onPressed: _savingPrevious ? null : _savePreviousImage,
                icon: const Icon(Icons.download, size: 18),
                label: Text(_savingPrevious
                    ? 'Lagrer...'
                    : 'Last ned forrige bilde'),
              ),
              const Divider(),
            ],

            // New image picker section
            if (_imageFile != null) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.file(
                  _imageFile!,
                  height: 200,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed:
                    _isLoading ? null : () => setState(() => _imageFile = null),
                child: const Text('Fjern bilde'),
              ),
            ] else ...[
              Container(
                height: 150,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.add_a_photo,
                        size: 40, color: Colors.grey),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        TextButton.icon(
                          onPressed: _isLoading ? null : _pickImage,
                          icon: const Icon(Icons.camera_alt),
                          label: const Text('Kamera'),
                        ),
                        TextButton.icon(
                          onPressed: _isLoading ? null : _pickFromGallery,
                          icon: const Icon(Icons.photo_library),
                          label: const Text('Galleri'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(_error!, style: const TextStyle(color: Colors.red)),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
          child: const Text('Avbryt'),
        ),
        ElevatedButton(
          onPressed: _isLoading ? null : _submitCheckin,
          style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
          child: _isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Sjekk inn',
                  style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }
}
