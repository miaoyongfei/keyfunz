import '../entities/progress.dart';

abstract interface class ProgressRepository {
  Future<Progress?> getProgress(int characterId, String moduleType, int level);
  Future<List<Progress>> getCharacterProgress(int characterId);
  Future<Progress> saveProgress(Progress progress);
  Future<void> unlockNextLevel(int characterId, String moduleType, int currentLevel);
  Future<Map<String, int>> getModuleProgress(int characterId);
}
