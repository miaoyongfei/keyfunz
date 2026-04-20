import 'package:equatable/equatable.dart';

enum BadgeRarity {
  common,
  uncommon,
  rare,
  epic,
  legendary,
  mythic,
}

class Badge extends Equatable {
  final int? id;
  final int characterId;
  final String badgeId;
  final String badgeName;
  final String theme;
  final BadgeRarity rarity;
  final bool unlocked;
  final DateTime? unlockedAt;

  const Badge({
    this.id,
    required this.characterId,
    required this.badgeId,
    required this.badgeName,
    required this.theme,
    required this.rarity,
    this.unlocked = false,
    this.unlockedAt,
  });

  @override
  List<Object?> get props => [
        id,
        characterId,
        badgeId,
        badgeName,
        theme,
        rarity,
        unlocked,
        unlockedAt,
      ];

  Badge copyWith({
    int? id,
    int? characterId,
    String? badgeId,
    String? badgeName,
    String? theme,
    BadgeRarity? rarity,
    bool? unlocked,
    DateTime? unlockedAt,
  }) {
    return Badge(
      id: id ?? this.id,
      characterId: characterId ?? this.characterId,
      badgeId: badgeId ?? this.badgeId,
      badgeName: badgeName ?? this.badgeName,
      theme: theme ?? this.theme,
      rarity: rarity ?? this.rarity,
      unlocked: unlocked ?? this.unlocked,
      unlockedAt: unlockedAt ?? this.unlockedAt,
    );
  }
}

class BadgeConfig extends Equatable {
  final String badgeId;
  final String badgeName;
  final String theme;
  final BadgeRarity rarity;
  final int cost;

  const BadgeConfig({
    required this.badgeId,
    required this.badgeName,
    required this.theme,
    required this.rarity,
    required this.cost,
  });

  @override
  List<Object?> get props => [badgeId, badgeName, theme, rarity, cost];
}
