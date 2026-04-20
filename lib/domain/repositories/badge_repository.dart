import '../entities/badge.dart';

abstract interface class BadgeRepository {
  Future<List<Badge>> getCharacterBadges(int characterId);
  Future<Badge?> getBadge(int characterId, String badgeId);
  Future<Badge> saveBadge(Badge badge);
  Future<void> unlockBadge(int characterId, String badgeId);
  Future<List<BadgeConfig>> getAllBadgeConfigs();
  Future<BadgeRarity> getHighestRarity(int characterId);
}
