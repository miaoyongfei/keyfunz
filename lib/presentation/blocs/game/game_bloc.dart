import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'game_event.dart';
import 'game_state.dart';

class GameBloc extends Bloc<GameEvent, GameState> {
  Timer? _timer;
  static const _tickDuration = Duration(seconds: 1);

  GameBloc() : super(const GameState()) {
    on<GameStarted>(_onGameStarted);
    on<GameWordSubmitted>(_onWordSubmitted);
    on<GameTimerTick>(_onTimerTick);
    on<GamePaused>(_onGamePaused);
    on<GameResumed>(_onGameResumed);
    on<GameEnded>(_onGameEnded);
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(_tickDuration, (_) {
      add(const GameTimerTick());
    });
  }

  Future<void> _onGameStarted(
    GameStarted event,
    Emitter<GameState> emit,
  ) async {
    emit(state.copyWith(status: GameStatus.loading));

    try {
      final words = _generateWords(event.gameType, event.difficulty);
      final timePerWord = _getTimePerWord(event.difficulty);

      emit(state.copyWith(
        status: GameStatus.playing,
        characterId: event.characterId,
        gameType: event.gameType,
        difficulty: event.difficulty,
        health: 100,
        score: 0,
        words: words,
        wordIndex: 0,
        currentWord: words.isNotEmpty ? words[0] : '',
        timeRemaining: timePerWord,
      ));

      _startTimer();
    } on Exception catch (e) {
      emit(state.copyWith(
        status: GameStatus.initial,
        errorMessage: e.toString(),
      ));
    }
  }

  void _onWordSubmitted(
    GameWordSubmitted event,
    Emitter<GameState> emit,
  ) {
    if (state.status != GameStatus.playing) return;

    final submitted = event.word.trim().toLowerCase();
    final expected = state.currentWord.toLowerCase();

    if (submitted == expected) {
      // Correct word - increment trigger for animation
      final newScore = state.score + _calculateWordScore();
      final newIndex = state.wordIndex + 1;

      if (newIndex >= state.words.length) {
        // Game completed
        _timer?.cancel();
        emit(state.copyWith(
          score: newScore,
          wordIndex: newIndex,
          status: GameStatus.completed,
          finalScore: newScore,
          animationTrigger: state.animationTrigger + 1,
        ));
      } else {
        // Next word
        final timePerWord = _getTimePerWord(state.difficulty!);
        emit(state.copyWith(
          score: newScore,
          wordIndex: newIndex,
          currentWord: state.words[newIndex],
          timeRemaining: timePerWord,
          animationTrigger: state.animationTrigger + 1,
        ));
      }
    } else {
      // Wrong word - lose health
      final newHealth = state.health - 10;
      if (newHealth <= 0) {
        _timer?.cancel();
        emit(state.copyWith(
          health: 0,
          status: GameStatus.gameOver,
          finalScore: state.score,
          animationTrigger: state.animationTrigger + 1,
        ));
      } else {
        emit(state.copyWith(
          health: newHealth,
          animationTrigger: state.animationTrigger + 1,
        ));
      }
    }
  }

  void _onTimerTick(
    GameTimerTick event,
    Emitter<GameState> emit,
  ) {
    if (state.status != GameStatus.playing) return;

    final newTime = state.timeRemaining - 1;
    if (newTime <= 0) {
      // Time ran out for this word
      final newHealth = state.health - 10;
      if (newHealth <= 0) {
        _timer?.cancel();
        emit(state.copyWith(
          health: 0,
          status: GameStatus.gameOver,
          finalScore: state.score,
          animationTrigger: state.animationTrigger + 1,
        ));
      } else {
        // Move to next word
        final newIndex = state.wordIndex + 1;
        if (newIndex >= state.words.length) {
          _timer?.cancel();
          emit(state.copyWith(
            score: state.score,
            wordIndex: newIndex,
            status: GameStatus.completed,
            finalScore: state.score,
            animationTrigger: state.animationTrigger + 1,
          ));
        } else {
          final timePerWord = _getTimePerWord(state.difficulty!);
          emit(state.copyWith(
            health: newHealth,
            wordIndex: newIndex,
            currentWord: state.words[newIndex],
            timeRemaining: timePerWord,
            animationTrigger: state.animationTrigger + 1,
          ));
        }
      }
    } else {
      emit(state.copyWith(timeRemaining: newTime));
    }
  }

  void _onGamePaused(
    GamePaused event,
    Emitter<GameState> emit,
  ) {
    _timer?.cancel();
    emit(state.copyWith(status: GameStatus.paused));
  }

  void _onGameResumed(
    GameResumed event,
    Emitter<GameState> emit,
  ) {
    emit(state.copyWith(status: GameStatus.playing));
    _startTimer();
  }

  void _onGameEnded(
    GameEnded event,
    Emitter<GameState> emit,
  ) {
    _timer?.cancel();
    emit(state.copyWith(
      status: GameStatus.gameOver,
      finalScore: state.score,
    ));
  }

  List<String> _generateWords(GameType type, GameDifficulty difficulty) {
    // Generate a fixed set of words for the game
    // In real implementation, this would load from assets based on module
    const allWords = [
      'apple', 'banana', 'cherry', 'dragon', 'elephant',
      'flower', 'garden', 'hammer', 'island', 'jacket',
      'keyboard', 'lemon', 'mountain', 'notebook', 'orange',
      'penguin', 'queen', 'rainbow', 'sunset', 'thunder',
      'umbrella', 'village', 'window', 'yellow', 'zebra',
      'bird', 'cloud', 'dream', 'earth', 'fire',
      'grass', 'heart', 'ice', 'jungle', 'king',
      'lake', 'moon', 'night', 'ocean', 'planet',
    ];

    // Shuffle and take a certain number based on difficulty
    final shuffled = List<String>.from(allWords)..shuffle();
    final count = switch (difficulty) {
      GameDifficulty.easy => 10,
      GameDifficulty.hard => 15,
      GameDifficulty.hell => 20,
    };

    return shuffled.take(count).toList();
  }

  int _getTimePerWord(GameDifficulty difficulty) {
    return switch (difficulty) {
      GameDifficulty.easy => 10,
      GameDifficulty.hard => 7,
      GameDifficulty.hell => 3,
    };
  }

  int _calculateWordScore() {
    // Base score plus time bonus
    final baseScore = 10;
    final timeBonus = state.timeRemaining * 2;
    final difficultyBonus = switch (state.difficulty) {
      GameDifficulty.easy => 1,
      GameDifficulty.hard => 2,
      GameDifficulty.hell => 3,
      null => 1,
    };
    return (baseScore + timeBonus) * difficultyBonus;
  }
}
