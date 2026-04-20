import '../../domain/entities/character.dart';
import '../../domain/repositories/character_repository.dart';
import '../datasources/local_database.dart';

class CharacterRepositoryImpl implements CharacterRepository {
  final LocalDatabase _database;

  CharacterRepositoryImpl(this._database);

  @override
  Future<List<Character>> getCharacters(int userId) async {
    final db = await _database.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'characters',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'created_at DESC',
    );
    return maps.map((map) => _fromMap(map)).toList();
  }

  @override
  Future<Character?> getCharacter(int id) async {
    final db = await _database.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'characters',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isEmpty) return null;
    return _fromMap(maps.first);
  }

  @override
  Future<Character> createCharacter(Character character) async {
    final db = await _database.database;
    final id = await db.insert('characters', _toMap(character));

    // Create initial points record
    await db.insert('character_points', {
      'character_id': id,
      'total_points': 0,
      'current_points': 0,
      'total_badges': 0,
      'updated_at': DateTime.now().toIso8601String(),
    });

    return character.copyWith(id: id);
  }

  @override
  Future<Character> updateCharacter(Character character) async {
    final db = await _database.database;
    await db.update(
      'characters',
      _toMap(character),
      where: 'id = ?',
      whereArgs: [character.id],
    );
    return character;
  }

  @override
  Future<void> deleteCharacter(int id) async {
    final db = await _database.database;
    await db.delete(
      'characters',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  @override
  Future<int> getCharacterCount(int userId) async {
    final db = await _database.database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM characters WHERE user_id = ?',
      [userId],
    );
    return result.first['count'] as int;
  }

  Character _fromMap(Map<String, dynamic> map) {
    return Character(
      id: map['id'] as int,
      userId: map['user_id'] as int,
      name: map['name'] as String,
      bio: map['bio'] as String?,
      avatarId: map['avatar_id'] as int,
      themeId: map['theme_id'] as String,
      title: map['title'] as String?,
      avatarFrame: map['avatar_frame'] as String?,
      hasSeenGuide: map['has_seen_guide'] as int? ?? 0,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, dynamic> _toMap(Character character) {
    // user_id is NOT NULL in DB schema — always required
    assert(character.userId > 0, 'userId must be set when creating character');
    return {
      if (character.id != null) 'id': character.id,
      'user_id': character.userId,
      'name': character.name,
      'bio': character.bio,
      'avatar_id': character.avatarId,
      'theme_id': character.themeId,
      'title': character.title,
      'avatar_frame': character.avatarFrame,
      'has_seen_guide': character.hasSeenGuide,
      'created_at': character.createdAt.toIso8601String(),
    };
  }
}
