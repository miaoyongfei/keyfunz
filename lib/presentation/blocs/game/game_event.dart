import 'package:equatable/equatable.dart';

enum GameType { frogCrossing, shooting }

enum GameDifficulty { easy, hard, hell }

sealed class GameEvent extends Equatable {
  const GameEvent();

  @override
  List<Object?> get props => [];
}

class GameStarted extends GameEvent {
  final int characterId;
  final GameType gameType;
  final GameDifficulty difficulty;

  const GameStarted({
    required this.characterId,
    required this.gameType,
    required this.difficulty,
  });

  @override
  List<Object?> get props => [characterId, gameType, difficulty];
}

class GameWordSubmitted extends GameEvent {
  final String word;

  const GameWordSubmitted(this.word);

  @override
  List<Object?> get props => [word];
}

class GameTimerTick extends GameEvent {
  const GameTimerTick();
}

class GamePaused extends GameEvent {
  const GamePaused();
}

class GameResumed extends GameEvent {
  const GameResumed();
}

class GameEnded extends GameEvent {
  const GameEnded();
}
