import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/entities/character.dart';
import '../../../domain/repositories/character_repository.dart';
import 'character_event.dart';
import 'character_state.dart';

class CharacterBloc extends Bloc<CharacterEvent, CharacterState> {
  final CharacterRepository _characterRepository;

  CharacterBloc(this._characterRepository) : super(const CharacterInitial()) {
    on<CharacterLoadRequested>(_onLoadRequested);
    on<CharacterSelected>(_onSelected);
    on<CharacterCreateRequested>(_onCreateRequested);
    on<CharacterUpdateRequested>(_onUpdateRequested);
    on<CharacterDeleteRequested>(_onDeleteRequested);
  }

  Future<void> _onLoadRequested(
    CharacterLoadRequested event,
    Emitter<CharacterState> emit,
  ) async {
    emit(const CharacterLoading());
    try {
      final characters = await _characterRepository.getCharacters(event.userId);
      emit(CharacterLoaded(
        characters: characters,
        selectedCharacter: characters.isNotEmpty ? characters.first : null,
      ));
    } on Exception catch (e) {
      emit(CharacterError(e.toString()));
    }
  }

  void _onSelected(
    CharacterSelected event,
    Emitter<CharacterState> emit,
  ) {
    final currentState = state;
    if (currentState is CharacterLoaded) {
      emit(currentState.copyWith(selectedCharacter: event.character));
    }
  }

  Future<void> _onCreateRequested(
    CharacterCreateRequested event,
    Emitter<CharacterState> emit,
  ) async {
    final currentState = state;

    // If not yet loaded (e.g. user navigated directly to create screen),
    // load first so we have a valid CharacterLoaded state.
    if (currentState is! CharacterLoaded) {
      emit(const CharacterLoading());
      try {
        final existing = await _characterRepository.getCharacters(event.userId);
        if (existing.length >= 5) {
          emit(const CharacterError('角色数量已达上限（5个）'));
          return;
        }
        final character = Character(
          userId: event.userId,
          name: event.name,
          bio: event.bio,
          avatarId: event.avatarId,
          themeId: event.themeId,
          createdAt: DateTime.now(),
        );
        final created = await _characterRepository.createCharacter(character);
        emit(CharacterLoaded(
          characters: [created, ...existing],
          selectedCharacter: created,
        ));
        return;
      } on Exception catch (e) {
        emit(CharacterError(e.toString()));
        return;
      }
    }

    // Normal path: already in CharacterLoaded state
    if (currentState.characters.length >= 5) {
      emit(const CharacterError('角色数量已达上限（5个）'));
      return;
    }

    emit(const CharacterLoading());
    try {
      final character = Character(
        userId: event.userId,
        name: event.name,
        bio: event.bio,
        avatarId: event.avatarId,
        themeId: event.themeId,
        createdAt: DateTime.now(),
      );
      final created = await _characterRepository.createCharacter(character);
      final updatedList = [created, ...currentState.characters];
      emit(CharacterLoaded(
        characters: updatedList,
        selectedCharacter: created,
      ));
    } on Exception catch (e) {
      emit(CharacterError(e.toString()));
    }
  }

  Future<void> _onUpdateRequested(
    CharacterUpdateRequested event,
    Emitter<CharacterState> emit,
  ) async {
    final currentState = state;
    if (currentState is! CharacterLoaded) return;

    try {
      final updated = await _characterRepository.updateCharacter(event.character);
      final updatedList = currentState.characters.map((c) {
        return c.id == updated.id ? updated : c;
      }).toList();
      emit(CharacterLoaded(
        characters: updatedList,
        selectedCharacter: currentState.selectedCharacter?.id == updated.id
            ? updated
            : currentState.selectedCharacter,
      ));
    } on Exception catch (e) {
      emit(CharacterError(e.toString()));
    }
  }

  Future<void> _onDeleteRequested(
    CharacterDeleteRequested event,
    Emitter<CharacterState> emit,
  ) async {
    final currentState = state;
    if (currentState is! CharacterLoaded) return;

    try {
      await _characterRepository.deleteCharacter(event.characterId);
      final updatedList = currentState.characters
          .where((c) => c.id != event.characterId)
          .toList();
      emit(CharacterLoaded(
        characters: updatedList,
        selectedCharacter: updatedList.isNotEmpty ? updatedList.first : null,
      ));
    } on Exception catch (e) {
      emit(CharacterError(e.toString()));
    }
  }
}
