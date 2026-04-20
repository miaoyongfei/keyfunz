import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import '../../domain/entities/progress.dart';
import '../../domain/repositories/progress_repository.dart';
import '../datasources/local_database.dart';

class ProgressRepositoryImpl implements ProgressRepository {
  final LocalDatabase _database;

  ProgressRepositoryImpl(this._database);

  @override
  Future<Progress?> getProgress(int characterId, String moduleType, int level) async {
    final db = await _database.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'progress',
      where: 'character_id = ? AND module_type = ? AND level = ?',
      whereArgs: [characterId, moduleType, level],
    );
    if (maps.isEmpty) return null;
    return _fromMap(maps.first);
  }

  @override
  Future<List<Progress>> getCharacterProgress(int characterId) async {
    final db = await _database.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'progress',
      where: 'character_id = ?',
      whereArgs: [characterId],
    );
    return maps.map((map) => _fromMap(map)).toList();
  }

  @override
  Future<Progress> saveProgress(Progress progress) async {
    final db = await _database.database;
    final existing = await getProgress(
      progress.characterId,
      progress.moduleType,
      progress.level,
    );

    if (existing == null) {
      final id = await db.insert('progress', _toMap(progress));
      return progress.copyWith(id: id);
    } else {
      await db.update(
        'progress',
        _toMap(progress),
        where: 'id = ?',
        whereArgs: [existing.id],
      );
      return progress.copyWith(id: existing.id);
    }
  }

  @override
  Future<void> unlockNextLevel(
    int characterId,
    String moduleType,
    int currentLevel,
  ) async {
    final db = await _database.database;
    await db.insert(
      'progress',
      {
        'character_id': characterId,
        'module_type': moduleType,
        'level': currentLevel + 1,
        'unlocked': 1,
        'completed': 0,
        'best_score': 0,
        'best_wpm': 0,
        'best_accuracy': 0.0,
        'total_key_count': 0,
        'total_char_count': 0,
        'total_time_ms': 0,
        'attempt_count': 0,
        'updated_at': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  @override
  Future<Map<String, int>> getModuleProgress(int characterId) async {
    final db = await _database.database;
    final List<Map<String, dynamic>> maps = await db.rawQuery('''
      SELECT module_type, COUNT(*) as completed
      FROM progress
      WHERE character_id = ? AND completed = 1
      GROUP BY module_type
    ''', [characterId]);

    final result = <String, int>{};
    for (final map in maps) {
      result[map['module_type'] as String] = map['completed'] as int;
    }
    return result;
  }

  Progress _fromMap(Map<String, dynamic> map) {
    return Progress(
      id: map['id'] as int,
      characterId: map['character_id'] as int,
      moduleType: map['module_type'] as String,
      level: map['level'] as int,
      unlocked: map['unlocked'] as int,
      completed: map['completed'] as int,
      bestScore: map['best_score'] as int,
      bestWpm: map['best_wpm'] as int,
      bestAccuracy: (map['best_accuracy'] as num).toDouble(),
      totalKeyCount: map['total_key_count'] as int,
      totalCharCount: map['total_char_count'] as int,
      totalTimeMs: map['total_time_ms'] as int,
      attemptCount: map['attempt_count'] as int,
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }

  Map<String, dynamic> _toMap(Progress progress) {
    return {
      if (progress.id != null) 'id': progress.id,
      'character_id': progress.characterId,
      'module_type': progress.moduleType,
      'level': progress.level,
      'unlocked': progress.unlocked,
      'completed': progress.completed,
      'best_score': progress.bestScore,
      'best_wpm': progress.bestWpm,
      'best_accuracy': progress.bestAccuracy,
      'total_key_count': progress.totalKeyCount,
      'total_char_count': progress.totalCharCount,
      'total_time_ms': progress.totalTimeMs,
      'attempt_count': progress.attemptCount,
      'updated_at': progress.updatedAt.toIso8601String(),
    };
  }
}
