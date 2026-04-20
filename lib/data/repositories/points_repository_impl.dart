import '../../domain/entities/points.dart';
import '../../domain/repositories/points_repository.dart';
import '../datasources/local_database.dart';

class PointsRepositoryImpl implements PointsRepository {
  final LocalDatabase _database;

  PointsRepositoryImpl(this._database);

  @override
  Future<CharacterPoints?> getPoints(int characterId) async {
    final db = await _database.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'character_points',
      where: 'character_id = ?',
      whereArgs: [characterId],
    );
    if (maps.isEmpty) return null;
    return _pointsFromMap(maps.first);
  }

  @override
  Future<CharacterPoints> createPoints(int characterId) async {
    final db = await _database.database;
    final now = DateTime.now();
    final id = await db.insert('character_points', {
      'character_id': characterId,
      'total_points': 0,
      'current_points': 0,
      'total_badges': 0,
      'updated_at': now.toIso8601String(),
    });
    return CharacterPoints(
      id: id,
      characterId: characterId,
      totalPoints: 0,
      currentPoints: 0,
      totalBadges: 0,
      updatedAt: now,
    );
  }

  @override
  Future<CharacterPoints> addPoints(
    int characterId,
    int points,
    String reason,
  ) async {
    final db = await _database.database;
    final current = await getPoints(characterId);
    if (current == null) {
      throw Exception('Character points not found');
    }

    final now = DateTime.now();
    final newTotal = current.totalPoints + points;
    final newCurrent = current.currentPoints + points;

    await db.update(
      'character_points',
      {
        'total_points': newTotal,
        'current_points': newCurrent,
        'updated_at': now.toIso8601String(),
      },
      where: 'character_id = ?',
      whereArgs: [characterId],
    );

    await addHistory(PointsHistory(
      characterId: characterId,
      points: points,
      reason: reason,
      createdAt: now,
    ));

    return current.copyWith(
      totalPoints: newTotal,
      currentPoints: newCurrent,
      updatedAt: now,
    );
  }

  @override
  Future<CharacterPoints> spendPoints(
    int characterId,
    int points,
    String reason,
  ) async {
    final db = await _database.database;
    final current = await getPoints(characterId);
    if (current == null) {
      throw Exception('Character points not found');
    }
    if (current.currentPoints < points) {
      throw Exception('Insufficient points');
    }

    final now = DateTime.now();
    final newCurrent = current.currentPoints - points;

    await db.update(
      'character_points',
      {
        'current_points': newCurrent,
        'updated_at': now.toIso8601String(),
      },
      where: 'character_id = ?',
      whereArgs: [characterId],
    );

    await addHistory(PointsHistory(
      characterId: characterId,
      points: -points,
      reason: reason,
      createdAt: now,
    ));

    return current.copyWith(
      currentPoints: newCurrent,
      updatedAt: now,
    );
  }

  @override
  Future<List<PointsHistory>> getHistory(
    int characterId, {
    int limit = 50,
  }) async {
    final db = await _database.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'points_history',
      where: 'character_id = ?',
      whereArgs: [characterId],
      orderBy: 'created_at DESC',
      limit: limit,
    );
    return maps.map((map) => _historyFromMap(map)).toList();
  }

  @override
  Future<void> addHistory(PointsHistory history) async {
    final db = await _database.database;
    await db.insert('points_history', _historyToMap(history));
  }

  CharacterPoints _pointsFromMap(Map<String, dynamic> map) {
    return CharacterPoints(
      id: map['id'] as int,
      characterId: map['character_id'] as int,
      totalPoints: map['total_points'] as int,
      currentPoints: map['current_points'] as int,
      totalBadges: map['total_badges'] as int,
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }

  PointsHistory _historyFromMap(Map<String, dynamic> map) {
    return PointsHistory(
      id: map['id'] as int,
      characterId: map['character_id'] as int,
      points: map['points'] as int,
      reason: map['reason'] as String,
      sourceType: map['source_type'] as String?,
      sourceId: map['source_id'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, dynamic> _historyToMap(PointsHistory history) {
    return {
      if (history.id != null) 'id': history.id,
      'character_id': history.characterId,
      'points': history.points,
      'reason': history.reason,
      'source_type': history.sourceType,
      'source_id': history.sourceId,
      'created_at': history.createdAt.toIso8601String(),
    };
  }
}
