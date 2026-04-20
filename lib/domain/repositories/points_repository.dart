import '../entities/points.dart';

abstract interface class PointsRepository {
  Future<CharacterPoints?> getPoints(int characterId);
  Future<CharacterPoints> createPoints(int characterId);
  Future<CharacterPoints> addPoints(int characterId, int points, String reason);
  Future<CharacterPoints> spendPoints(int characterId, int points, String reason);
  Future<List<PointsHistory>> getHistory(int characterId, {int limit = 50});
  Future<void> addHistory(PointsHistory history);
}
