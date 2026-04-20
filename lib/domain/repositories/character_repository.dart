import '../entities/character.dart';

abstract interface class CharacterRepository {
  Future<List<Character>> getCharacters(int userId);
  Future<Character?> getCharacter(int id);
  Future<Character> createCharacter(Character character);
  Future<Character> updateCharacter(Character character);
  Future<void> deleteCharacter(int id);
  Future<int> getCharacterCount(int userId);
}
