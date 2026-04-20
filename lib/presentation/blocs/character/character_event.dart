import 'package:equatable/equatable.dart';
import '../../../domain/entities/character.dart';

sealed class CharacterEvent extends Equatable {
  const CharacterEvent();

  @override
  List<Object?> get props => [];
}

class CharacterLoadRequested extends CharacterEvent {
  final int userId;

  const CharacterLoadRequested(this.userId);

  @override
  List<Object?> get props => [userId];
}

class CharacterSelected extends CharacterEvent {
  final Character character;

  const CharacterSelected(this.character);

  @override
  List<Object?> get props => [character];
}

class CharacterCreateRequested extends CharacterEvent {
  final int userId;
  final String name;
  final String? bio;
  final int avatarId;
  final String themeId;

  const CharacterCreateRequested({
    required this.userId,
    required this.name,
    this.bio,
    required this.avatarId,
    required this.themeId,
  });

  @override
  List<Object?> get props => [userId, name, bio, avatarId, themeId];
}

class CharacterUpdateRequested extends CharacterEvent {
  final Character character;

  const CharacterUpdateRequested(this.character);

  @override
  List<Object?> get props => [character];
}

class CharacterDeleteRequested extends CharacterEvent {
  final int characterId;

  const CharacterDeleteRequested(this.characterId);

  @override
  List<Object?> get props => [characterId];
}
