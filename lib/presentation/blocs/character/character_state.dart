import 'package:equatable/equatable.dart';
import '../../../domain/entities/character.dart';

sealed class CharacterState extends Equatable {
  const CharacterState();

  @override
  List<Object?> get props => [];
}

class CharacterInitial extends CharacterState {
  const CharacterInitial();
}

class CharacterLoading extends CharacterState {
  const CharacterLoading();
}

class CharacterLoaded extends CharacterState {
  final List<Character> characters;
  final Character? selectedCharacter;

  const CharacterLoaded({
    required this.characters,
    this.selectedCharacter,
  });

  @override
  List<Object?> get props => [characters, selectedCharacter];

  CharacterLoaded copyWith({
    List<Character>? characters,
    Character? selectedCharacter,
  }) {
    return CharacterLoaded(
      characters: characters ?? this.characters,
      selectedCharacter: selectedCharacter ?? this.selectedCharacter,
    );
  }
}

class CharacterError extends CharacterState {
  final String message;

  const CharacterError(this.message);

  @override
  List<Object?> get props => [message];
}
