import 'dart:typed_data';

abstract class PessoaPhotoStorageService {
  Future<String> upload({
    required String pessoaId,
    required Uint8List bytes,
    required String contentType,
  });

  Future<void> deleteByUrl(String url);
}
