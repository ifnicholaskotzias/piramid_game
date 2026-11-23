import 'dart:typed_data';

import 'package:firebase_storage/firebase_storage.dart';

import 'pessoa_photo_storage_service.dart';

class FirebasePessoaPhotoStorageService implements PessoaPhotoStorageService {
  FirebasePessoaPhotoStorageService([FirebaseStorage? storage])
      : _storage = storage ?? FirebaseStorage.instance;

  final FirebaseStorage _storage;

  @override
  Future<String> upload({
    required String pessoaId,
    required Uint8List bytes,
    required String contentType,
  }) async {
    final extension = switch (contentType) {
      'image/png' => 'png',
      'image/webp' => 'webp',
      _ => 'jpg',
    };
    final reference = _storage.ref().child(
        'pessoas/$pessoaId/avatar_${DateTime.now().microsecondsSinceEpoch}.$extension');
    await reference.putData(
      bytes,
      SettableMetadata(contentType: contentType),
    );
    return reference.getDownloadURL();
  }

  @override
  Future<void> deleteByUrl(String url) => _storage.refFromURL(url).delete();
}
