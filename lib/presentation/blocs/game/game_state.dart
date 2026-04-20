import 'package:equatable/equatable.dart';
import 'game_event.dart';

enum GameStatus { initial, loading, playing, paused, completed, gameOver }

class GameState extends Equatable {
  final GameStatus status;
  final int? characterId;
  final GameType? gameType;
  final GameDifficulty? difficulty;
  final int health;
  final int score;
  final String currentWord;
  final List<String> words;
  final int wordIndex;
  final int timeRemaining;
  final int? finalScore;
  final String? errorMessage;
  final int animationTrigger;

  const GameState({
    this.status = GameStatus.initial,
    this.characterId,
    this.gameType,
    this.difficulty,
    this.health = 100,
    this.score = 0,
    this.currentWord = '',
    this.words = const [],
    this.wordIndex = 0,
    this.timeRemaining = 0,
    this.finalScore,
    this.errorMessage,
    this.animationTrigger = 0,
  });

  int get maxHealth => 100;

  int get timePerWord {
    switch (difficulty) {
      case GameDifficulty.easy:
        return 10;
      case GameDifficulty.hard:
        return 7;
      case GameDifficulty.hell:
        return 3;
      default:
        return 10;
    }
  }

  GameState copyWith({
    GameStatus? status,
    int? characterId,
    GameType? gameType,
    GameDifficulty? difficulty,
    int? health,
    int? score,
    String? currentWord,
    List<String>? words,
    int? wordIndex,
    int? timeRemaining,
    int? finalScore,
    String? errorMessage,
    int? animationTrigger,
  }) {
    return GameState(
      status: status ?? this.status,
      characterId: characterId ?? this.characterId,
      gameType: gameType ?? this.gameType,
      difficulty: difficulty ?? this.difficulty,
      health: health ?? this.health,
      score: score ?? this.score,
      currentWord: currentWord ?? this.currentWord,
      words: words ?? this.words,
      wordIndex: wordIndex ?? this.wordIndex,
      timeRemaining: timeRemaining ?? this.timeRemaining,
      finalScore: finalScore ?? this.finalScore,
      errorMessage: errorMessage ?? this.errorMessage,
      animationTrigger: animationTrigger ?? this.animationTrigger,
    );
  }

  @override
  List<Object?> get props => [
        status,
        characterId,
        gameType,
        difficulty,
        health,
        score,
        currentWord,
        words,
        wordIndex,
        timeRemaining,
        finalScore,
        errorMessage,
        animationTrigger,
      ];
}
