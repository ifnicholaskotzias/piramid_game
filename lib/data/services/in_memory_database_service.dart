import 'document_database_service.dart';

class InMemoryDatabaseService implements DocumentDatabaseService {
  final Map<String, Map<String, Map<String, dynamic>>> _collections = {};
  int _nextId = 1;

  Map<String, Map<String, dynamic>> _collection(String name) =>
      _collections.putIfAbsent(name, () => {});

  @override
  Future<DocumentRecord?> getDocument(String collection, String id) async {
    final data = _collection(collection)[id];
    if (data == null) return null;
    return DocumentRecord(id: id, data: _copy(data));
  }

  @override
  Future<List<DocumentRecord>> getDocuments(
    String collection, {
    List<QueryFilter> filters = const [],
  }) async {
    return [
      for (final entry in _collection(collection).entries)
        if (_matches(entry.value, filters))
          DocumentRecord(id: entry.key, data: _copy(entry.value)),
    ];
  }

  @override
  Future<String> addDocument(String collection, Map<String, dynamic> data) async {
    final id = 'doc${_nextId++}';
    _collection(collection)[id] = _copy(data);
    return id;
  }

  @override
  Future<void> setDocument(String collection, String id, Map<String, dynamic> data) async {
    _collection(collection)[id] = _copy(data);
  }

  @override
  Future<void> deleteDocument(String collection, String id) async {
    _collection(collection).remove(id);
  }

  @override
  Future<void> deleteDocuments(String collection, {required List<QueryFilter> filters}) async {
    _collection(collection).removeWhere((_, data) => _matches(data, filters));
  }

  bool _matches(Map<String, dynamic> data, List<QueryFilter> filters) {
    return filters.every((f) => data[f.field] == f.value);
  }

  Map<String, dynamic> _copy(Map<String, dynamic> data) => Map<String, dynamic>.from(data);
}
