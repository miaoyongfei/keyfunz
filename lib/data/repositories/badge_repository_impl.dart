import '../../domain/entities/badge.dart';
import '../../domain/repositories/badge_repository.dart';
import '../datasources/local_database.dart';

class BadgeRepositoryImpl implements BadgeRepository {
  final LocalDatabase _database;

  BadgeRepositoryImpl(this._database);

  @override
  Future<List<Badge>> getCharacterBadges(int characterId) async {
    final db = await _database.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'character_badges',
      where: 'character_id = ?',
      whereArgs: [characterId],
    );
    return maps.map((map) => _fromMap(map)).toList();
  }

  @override
  Future<Badge?> getBadge(int characterId, String badgeId) async {
    final db = await _database.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'character_badges',
      where: 'character_id = ? AND badge_id = ?',
      whereArgs: [characterId, badgeId],
    );
    if (maps.isEmpty) return null;
    return _fromMap(maps.first);
  }

  @override
  Future<Badge> saveBadge(Badge badge) async {
    final db = await _database.database;
    final existing = await getBadge(badge.characterId, badge.badgeId);

    if (existing == null) {
      final id = await db.insert('character_badges', _toMap(badge));
      return badge.copyWith(id: id);
    } else {
      await db.update(
        'character_badges',
        _toMap(badge),
        where: 'id = ?',
        whereArgs: [existing.id],
      );
      return badge.copyWith(id: existing.id);
    }
  }

  @override
  Future<void> unlockBadge(int characterId, String badgeId) async {
    final db = await _database.database;
    await db.update(
      'character_badges',
      {
        'unlocked': 1,
        'unlocked_at': DateTime.now().toIso8601String(),
      },
      where: 'character_id = ? AND badge_id = ?',
      whereArgs: [characterId, badgeId],
    );
  }

  @override
  Future<List<BadgeConfig>> getAllBadgeConfigs() async {
    // Badge configurations - in a real app these might come from a config file
    // For now, return a predefined list of badge definitions
    return const [
      BadgeConfig(
        badgeId: 'first_step',
        badgeName: '初出茅庐',
        theme: 'beginner',
        rarity: BadgeRarity.common,
        cost: 0,
      ),
      BadgeConfig(
        badgeId: 'speed_demon',
        badgeName: '速度之星',
        theme: 'speed',
        rarity: BadgeRarity.uncommon,
        cost: 100,
      ),
      BadgeConfig(
        badgeId: 'accuracy_master',
        badgeName: '精准大师',
        theme: 'accuracy',
        rarity: BadgeRarity.rare,
        cost: 150,
      ),
      BadgeConfig(
        badgeId: 'poetry_master',
        badgeName: '诗词达人',
        theme: 'poetry',
        rarity: BadgeRarity.epic,
        cost: 300,
      ),
      BadgeConfig(
        badgeId: 'english_champion',
        badgeName: '英语冠军',
        theme: 'english',
        rarity: BadgeRarity.legendary,
        cost: 500,
      ),
      BadgeConfig(
        badgeId: 'typing_legend',
        badgeName: '打字传奇',
        theme: 'typing',
        rarity: BadgeRarity.mythic,
        cost: 1000,
      ),
    ];
  }

  @override
  Future<BadgeRarity> getHighestRarity(int characterId) async {
    final badges = await getCharacterBadges(characterId);
    if (badges.isEmpty) return BadgeRarity.common;

    BadgeRarity highest = BadgeRarity.common;
    for (final badge in badges) {
      if (badge.rarity.index > highest.index) {
        highest = badge.rarity;
      }
    }
    return highest;
  }

  Badge _fromMap(Map<String, dynamic> map) {
    return Badge(
      id: map['id'] as int,
      characterId: map['character_id'] as int,
      badgeId: map['badge_id'] as String,
      badgeName: map['badge_name'] as String,
      theme: map['theme'] as String,
      rarity: _rarityFromString(map['rarity'] as String),
      unlocked: map['unlocked'] as int == 1,
      unlockedAt: map['unlocked_at'] != null
          ? DateTime.parse(map['unlocked_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> _toMap(Badge badge) {
    return {
      if (badge.id != null) 'id': badge.id,
      'character_id': badge.characterId,
      'badge_id': badge.badgeId,
      'badge_name': badge.badgeName,
      'theme': badge.theme,
      'rarity': badge.rarity.name,
      'unlocked': badge.unlocked ? 1 : 0,
      'unlocked_at': badge.unlockedAt?.toIso8601String(),
    };
  }

  BadgeRarity _rarityFromString(String value) {
    return BadgeRarity.values.firstWhere(
      (e) => e.name == value,
      orElse: () => BadgeRarity.common,
    );
  }
}
