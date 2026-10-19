import 'package:cloud_firestore/cloud_firestore.dart';

import 'document_database_service.dart';

class FirestoreService implements DocumentDatabaseService {
  FirestoreService([FirebaseFirestore? firestore])
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  static const int _tamanhoLote = 400;

  @override
  Future<DocumentRecord?> getDocument(String collection, String id) {
    return _guard(() async {
      final snapshot = await _db.collection(collection).doc(id).get();
      final data = snapshot.data();
      if (!snapshot.exists || data == null) return null;
      return DocumentRecord(id: snapshot.id, data: _fromFirestore(data));
    });
  }

  @override
  Future<List<DocumentRecord>> getDocuments(
    String collection, {
    List<QueryFilter> filters = const [],
  }) {
    return _guard(() async {
      final snapshot = await _query(collection, filters).get();
      return [
        for (final doc in snapshot.docs)
          DocumentRecord(id: doc.id, data: _fromFirestore(doc.data())),
      ];
    });
  }

  @override
  Future<String> addDocument(String collection, Map<String, dynamic> data) {
    return _guard(() async {
      final ref = await _db.collection(collection).add(_toFirestore(data));
      return ref.id;
    });
  }

  @override
  Future<void> setDocument(String collection, String id, Map<String, dynamic> data) {
    return _guard(() => _db.collection(collection).doc(id).set(_toFirestore(data)));
  }

  @override
  Future<void> deleteDocument(String collection, String id) {
    return _guard(() => _db.collection(collection).doc(id).delete());
  }

  @override
  Future<void> deleteDocuments(String collection, {required List<QueryFilter> filters}) {
    return _guard(() async {
      final snapshot = await _query(collection, filters).get();
      final docs = snapshot.docs;
      for (var i = 0; i < docs.length; i += _tamanhoLote) {
        final batch = _db.batch();
        for (final doc in docs.skip(i).take(_tamanhoLote)) {
          batch.delete(doc.reference);
        }
        await batch.commit();
      }
    });
  }

  Query<Map<String, dynamic>> _query(String collection, List<QueryFilter> filters) {
    Query<Map<String, dynamic>> query = _db.collection(collection);
    for (final filter in filters) {
      query = query.where(filter.field, isEqualTo: filter.value);
    }
    return query;
  }

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on FirebaseException catch (e) {
      throw DatabaseException(_mensagem(e), code: e.code);
    }
  }

  String _mensagem(FirebaseException e) {
    switch (e.code) {
      case 'permission-denied':
        return 'Sem permissão para acessar os dados. Verifique as regras do Firestore.';
      case 'unavailable':
      case 'deadline-exceeded':
        return 'Não foi possível conectar ao servidor. Verifique sua internet.';
      case 'not-found':
        return 'Registro não encontrado.';
      case 'unauthenticated':
        return 'Sessão expirada. Faça login novamente.';
      default:
        return 'Erro ao acessar o banco de dados (${e.code}).';
    }
  }

  Map<String, dynamic> _toFirestore(Map<String, dynamic> data) {
    return data.map((key, value) => MapEntry(key, _encode(value)));
  }

  Object? _encode(Object? value) {
    if (value is DateTime) return Timestamp.fromDate(value);
    if (value is Map) {
      return value.map((k, v) => MapEntry(k as String, _encode(v)));
    }
    if (value is List) return value.map(_encode).toList();
    return value;
  }

  Map<String, dynamic> _fromFirestore(Map<String, dynamic> data) {
    return data.map((key, value) => MapEntry(key, _decode(value)));
  }

  Object? _decode(Object? value) {
    if (value is Timestamp) return value.toDate();
    if (value is Map) {
      return value.map((k, v) => MapEntry(k as String, _decode(v)));
    }
    if (value is List) return value.map(_decode).toList();
    return value;
  }
}
