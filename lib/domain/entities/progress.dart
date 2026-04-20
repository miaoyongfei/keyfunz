import 'package:equatable/equatable.dart';

class Progress extends Equatable {
  final int? id;
  final int characterId;
  final String moduleType;
  final int level;
  final int unlocked;
  final int completed;
  final int bestScore;
  final int bestWpm;
  final double bestAccuracy;
  final int totalKeyCount;
  final int totalCharCount;
  final int totalTimeMs;
  final int attemptCount;
  final DateTime updatedAt;

  const Progress({
    this.id,
    required this.characterId,
    required this.moduleType,
    required this.level,
    this.unlocked = 0,
    this.completed = 0,
    this.bestScore = 0,
    this.bestWpm = 0,
    this.bestAccuracy = 0.0,
    this.totalKeyCount = 0,
    this.totalCharCount = 0,
    this.totalTimeMs = 0,
    this.attemptCount = 0,
    required this.updatedAt,
  });

  @override
  List<Object?> get props => [
        id,
        characterId,
        moduleType,
        level,
        unlocked,
        completed,
        bestScore,
        bestWpm,
        bestAccuracy,
        totalKeyCount,
        totalCharCount,
        totalTimeMs,
        attemptCount,
        updatedAt,
      ];

  Progress copyWith({
    int? id,
    int? characterId,
    String? moduleType,
    int? level,
    int? unlocked,
    int? completed,
    int? bestScore,
    int? bestWpm,
    double? bestAccuracy,
    int? totalKeyCount,
    int? totalCharCount,
    int? totalTimeMs,
    int? attemptCount,
    DateTime? updatedAt,
  }) {
    return Progress(
      id: id ?? this.id,
      characterId: characterId ?? this.characterId,
      moduleType: moduleType ?? this.moduleType,
      level: level ?? this.level,
      unlocked: unlocked ?? this.unlocked,
      completed: completed ?? this.completed,
      bestScore: bestScore ?? this.bestScore,
      bestWpm: bestWpm ?? this.bestWpm,
      bestAccuracy: bestAccuracy ?? this.bestAccuracy,
      totalKeyCount: totalKeyCount ?? this.totalKeyCount,
      totalCharCount: totalCharCount ?? this.totalCharCount,
      totalTimeMs: totalTimeMs ?? this.totalTimeMs,
      attemptCount: attemptCount ?? this.attemptCount,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
