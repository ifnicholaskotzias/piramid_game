abstract class LocalDatabaseService {
  Future<void> init();

  Future<int> insertStudentWithRatings({
    required Map<String, dynamic> studentMap,
    required List<Map<String, dynamic>> ratingMaps,
  });

  Future<void> updateStudentWithRatings({
    required int studentId,
    required Map<String, dynamic> studentMap,
    required List<Map<String, dynamic>> ratingMaps,
  });

  Future<void> deleteStudent(int studentId);

  Future<List<Map<String, dynamic>>> getAllStudents();

  Future<Map<String, dynamic>?> getStudentById(int studentId);

  Future<List<Map<String, dynamic>>> getRatingsByStudentId(int studentId);

  Future<String?> getSetting(String key);

  Future<void> setSetting(String key, String value);
}
