import 'package:equatable/equatable.dart';

sealed class TypingEvent extends Equatable {
  const TypingEvent();

  @override
  List<Object?> get props => [];
}

class TypingSessionStarted extends TypingEvent {
  final int characterId;
  final String moduleType;
  final int level;

  const TypingSessionStarted({
    required this.characterId,
    required this.moduleType,
    required this.level,
  });

  @override
  List<Object?> get props => [characterId, moduleType, level];
}

class TypingInputChanged extends TypingEvent {
  final String input;

  const TypingInputChanged(this.input);

  @override
  List<Object?> get props => [input];
}

class TypingSessionPaused extends TypingEvent {
  const TypingSessionPaused();
}

class TypingSessionResumed extends TypingEvent {
  const TypingSessionResumed();
}

class TypingSessionCompleted extends TypingEvent {
  const TypingSessionCompleted();
}

class TypingSessionCancelled extends TypingEvent {
  const TypingSessionCancelled();
}

class TypingTimerTicked extends TypingEvent {
  const TypingTimerTicked();
}
