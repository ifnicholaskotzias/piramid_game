import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import 'local_database_service.dart';

class DatabaseException implements Exception {
  final String message;
  DatabaseException(this.message);

  @override
  String toString() => message;
}

class SqfliteDatabaseService implements LocalDatabaseService {
  SqfliteDatabaseService({
    this.databaseName = 'piramid_game_ifpr.db',
    this.customPath,
  });

  final String databaseName;

  final String? customPath;

  static const int _databaseVersion = 1;

  Database? _database;

  Future<Database> get _db async {
    if (_database != null) return _database!;
    return _database = await _open();
  }

  @override
  Future<void> init() async {
    _database ??= await _open();
  }

  Future<Database> _open() async {
    try {
      final databasePath = customPath ?? p.join(await getDatabasesPath(), databaseName);

      return await openDatabase(
        databasePath,
        version: _databaseVersion,
        onConfigure: (db) async {
          await db.execute('PRAGMA foreign_keys = ON');
        },
        onCreate: (db, version) async {
          await _createTables(db);
        },
        onUpgrade: (db, oldVersion, newVersion) async {
        },
      );
    } catch (e) {
      throw DatabaseException('Não foi possível inicializar o banco de dados local: $e');
    }
  }

  Future<void> _createTables(Database db) async {
    await db.execute('''
      CREATE TABLE students (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        course TEXT NOT NULL,
        class_year INTEGER NOT NULL,
        nickname TEXT,
        birth_date TEXT NOT NULL,
        total_score INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE student_ratings (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        student_id INTEGER NOT NULL,
        criterion_key TEXT NOT NULL,
        score INTEGER NOT NULL CHECK (score BETWEEN 1 AND 5),
        FOREIGN KEY (student_id) REFERENCES students (id) ON DELETE CASCADE,
        UNIQUE (student_id, criterion_key)
      )
    ''');

    await db.execute('''
      CREATE TABLE app_settings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');

    await db.execute(
      'CREATE INDEX idx_student_ratings_student_id ON student_ratings (student_id)',
    );
  }

  @override
  Future<int> insertStudentWithRatings({
    required Map<String, dynamic> studentMap,
    required List<Map<String, dynamic>> ratingMaps,
  }) async {
    final db = await _db;
    try {
      return await db.transaction<int>((txn) async {
        final studentId = await txn.insert('students', studentMap);
        for (final ratingMap in ratingMaps) {
          await txn.insert('student_ratings', {
            ...ratingMap,
            'student_id': studentId,
          });
        }
        return studentId;
      });
    } catch (e) {
      throw DatabaseException('Não foi possível cadastrar o aluno: $e');
    }
  }

  @override
  Future<void> updateStudentWithRatings({
    required int studentId,
    required Map<String, dynamic> studentMap,
    required List<Map<String, dynamic>> ratingMaps,
  }) async {
    final db = await _db;
    try {
      await db.transaction((txn) async {
        await txn.update(
          'students',
          studentMap,
          where: 'id = ?',
          whereArgs: [studentId],
        );

        await txn.delete(
          'student_ratings',
          where: 'student_id = ?',
          whereArgs: [studentId],
        );

        for (final ratingMap in ratingMaps) {
          await txn.insert('student_ratings', {
            ...ratingMap,
            'student_id': studentId,
          });
        }
      });
    } catch (e) {
      throw DatabaseException('Não foi possível atualizar o aluno: $e');
    }
  }

  @override
  Future<void> deleteStudent(int studentId) async {
    final db = await _db;
    try {
      await db.transaction((txn) async {
        await txn.delete(
          'student_ratings',
          where: 'student_id = ?',
          whereArgs: [studentId],
        );
        await txn.delete('students', where: 'id = ?', whereArgs: [studentId]);
      });
    } catch (e) {
      throw DatabaseException('Não foi possível remover o aluno: $e');
    }
  }

  @override
  Future<List<Map<String, dynamic>>> getAllStudents() async {
    final db = await _db;
    try {
      return await db.query('students', orderBy: 'name COLLATE NOCASE ASC');
    } catch (e) {
      throw DatabaseException('Não foi possível carregar os alunos: $e');
    }
  }

  @override
  Future<Map<String, dynamic>?> getStudentById(int studentId) async {
    final db = await _db;
    try {
      final rows = await db.query(
        'students',
        where: 'id = ?',
        whereArgs: [studentId],
        limit: 1,
      );
      return rows.isEmpty ? null : rows.first;
    } catch (e) {
      throw DatabaseException('Não foi possível carregar o aluno: $e');
    }
  }

  @override
  Future<List<Map<String, dynamic>>> getRatingsByStudentId(int studentId) async {
    final db = await _db;
    try {
      return await db.query(
        'student_ratings',
        where: 'student_id = ?',
        whereArgs: [studentId],
      );
    } catch (e) {
      throw DatabaseException('Não foi possível carregar as avaliações do aluno: $e');
    }
  }

  @override
  Future<String?> getSetting(String key) async {
    final db = await _db;
    try {
      final rows = await db.query(
        'app_settings',
        where: 'key = ?',
        whereArgs: [key],
        limit: 1,
      );
      if (rows.isEmpty) return null;
      return rows.first['value'] as String?;
    } catch (e) {
      throw DatabaseException('Não foi possível carregar a configuração "$key": $e');
    }
  }

  @override
  Future<void> setSetting(String key, String value) async {
    final db = await _db;
    try {
      await db.insert(
        'app_settings',
        {'key': key, 'value': value},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (e) {
      throw DatabaseException('Não foi possível salvar a configuração "$key": $e');
    }
  }
}
