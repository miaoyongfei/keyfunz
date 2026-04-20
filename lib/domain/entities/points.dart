import 'package:equatable/equatable.dart';

class CharacterPoints extends Equatable {
  final int? id;
  final int characterId;
  final int totalPoints;
  final int currentPoints;
  final int totalBadges;
  final DateTime updatedAt;

  const CharacterPoints({
    this.id,
    required this.characterId,
    this.totalPoints = 0,
    this.currentPoints = 0,
    this.totalBadges = 0,
    required this.updatedAt,
  });

  @override
  List<Object?> get props => [
        id,
        characterId,
        totalPoints,
        currentPoints,
        totalBadges,
        updatedAt,
      ];

  CharacterPoints copyWith({
    int? id,
    int? characterId,
    int? totalPoints,
    int? currentPoints,
    int? totalBadges,
    DateTime? updatedAt,
  }) {
    return CharacterPoints(
      id: id ?? this.id,
      characterId: characterId ?? this.characterId,
      totalPoints: totalPoints ?? this.totalPoints,
      currentPoints: currentPoints ?? this.currentPoints,
      totalBadges: totalBadges ?? this.totalBadges,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class PointsHistory extends Equatable {
  final int? id;
  final int characterId;
  final int points;
  final String reason;
  final String? sourceType;
  final String? sourceId;
  final DateTime createdAt;

  const PointsHistory({
    this.id,
    required this.characterId,
    required this.points,
    required this.reason,
    this.sourceType,
    this.sourceId,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [
        id,
        characterId,
        points,
        reason,
        sourceType,
        sourceId,
        createdAt,
      ];
}
