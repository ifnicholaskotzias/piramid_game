class QueryFilter {
  final String field;
  final Object? value;

  const QueryFilter(this.field, this.value);
}

class DocumentRecord {
  final String id;
  final Map<String, dynamic> data;

  const DocumentRecord({required this.id, required this.data});
}

class DatabaseException implements Exception {
  final String message;
  final String? code;

  const DatabaseException(this.message, {this.code});

  @override
  String toString() => 'DatabaseException($code): $message';
}

abstract class DocumentDatabaseService {
  Future<DocumentRecord?> getDocument(String collection, String id);

  Future<List<DocumentRecord>> getDocuments(
    String collection, {
    List<QueryFilter> filters = const [],
  });

  Future<String> addDocument(String collection, Map<String, dynamic> data);

  Future<void> setDocument(String collection, String id, Map<String, dynamic> data);

  Future<void> deleteDocument(String collection, String id);

  Future<void> deleteDocuments(String collection, {required List<QueryFilter> filters});
}
