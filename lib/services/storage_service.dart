import 'dart:io';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:uuid/uuid.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Future<String> uploadCheckinImage({
    required String userId,
    required String destinationId,
    required File imageFile,
  }) async {
    final ref = _storage.ref().child('checkins/$userId/$destinationId.jpg');

    final uploadTask = await ref.putFile(
      imageFile,
      SettableMetadata(contentType: 'image/jpeg'),
    );

    return await uploadTask.ref.getDownloadURL();
  }

  Future<String> uploadDestinationImage(File imageFile) async {
    final uuid = const Uuid().v4();
    final ref = _storage.ref().child('destinations/$uuid.jpg');

    final uploadTask = await ref.putFile(
      imageFile,
      SettableMetadata(contentType: 'image/jpeg'),
    );

    return await uploadTask.ref.getDownloadURL();
  }
}
