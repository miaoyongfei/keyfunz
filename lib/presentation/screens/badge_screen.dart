import 'dart:convert';
import 'package:flutter/material.dart' hide Badge;
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/di/injection.dart';
import '../../data/datasources/local_database.dart';
import '../../domain/entities/badge.dart';
import '../blocs/character/character_bloc.dart';
import '../blocs/character/character_state.dart';

class BadgeScreen extends StatefulWidget {
  const BadgeScreen({super.key});

  @override
  State<BadgeScreen> createState() => _BadgeScreenState();
}

class _BadgeScreenState extends State<BadgeScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String? _selectedTheme;

  List<BadgeConfig> _allBadges = [];
  List<Badge> _characterBadges = [];
  int _currentPoints = 0;

  final List<Map<String, dynamic>> _themeTabs = [
    {'id': null, 'name': '全部'},
    {'id': 'default', 'name': '趣味学习'},
    {'id': 'nba', 'name': 'NBA'},
    {'id': 'music_star', 'name': '音乐'},
    {'id': 'movie_star', 'name': '电影'},
    {'id': 'ancient_china', 'name': '古风'},
    {'id': 'peppa_pig', 'name': '佩奇'},
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _themeTabs.length, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        setState(() {
          _selectedTheme = _themeTabs[_tabController.index]['id'] as String?;
        });
      }
    });
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final charState = context.read<CharacterBloc>().state;
    if (charState is! CharacterLoaded || charState.selectedCharacter == null) return;

    final characterId = charState.selectedCharacter!.id!;
    final db = getIt<LocalDatabase>();

    // Load character badges
    final badgeMaps = await db.database.then((db) => db.query(
      'character_badges',
      where: 'character_id = ?',
      whereArgs: [characterId],
    ));

    final characterBadges = badgeMaps.map((map) => Badge(
      id: map['id'] as int,
      characterId: map['character_id'] as int,
      badgeId: map['badge_id'] as String,
      badgeName: map['badge_name'] as String,
      theme: map['theme'] as String,
      rarity: _rarityFromString(map['rarity'] as String),
      unlocked: map['unlocked'] == 1,
      unlockedAt: map['unlocked_at'] != null
          ? DateTime.parse(map['unlocked_at'] as String)
          : null,
    )).toList();

    // Load points
    final pointsMaps = await db.database.then((db) => db.query(
      'character_points',
      where: 'character_id = ?',
      whereArgs: [characterId],
    ));

    int currentPoints = 0;
    if (pointsMaps.isNotEmpty) {
      currentPoints = pointsMaps.first['current_points'] as int;
    }

    // Build badge configs from points_system.json
    final badgeConfigs = await _loadBadgeConfigsFromJson();

    setState(() {
      _characterBadges = characterBadges;
      _currentPoints = currentPoints;
      _allBadges = badgeConfigs;
    });
  }

  Future<List<BadgeConfig>> _loadBadgeConfigsFromJson() async {
    try {
      final String jsonString = await rootBundle.loadString('assets/data/points_system.json');
      final Map<String, dynamic> jsonData = json.decode(jsonString);

      final List<BadgeConfig> badges = [];

      // Load progress badges (default theme)
      if (jsonData['badges'] != null) {
        final defaultBadges = jsonData['badges']['default'];
        if (defaultBadges != null && defaultBadges['badgeList'] != null) {
          for (final badge in defaultBadges['badgeList']) {
            badges.add(BadgeConfig(
              badgeId: badge['id'],
              badgeName: badge['name'],
              theme: 'default',
              rarity: BadgeRarity.common,
              cost: badge['points'] ?? 0,
            ));
          }
        }
      }

      // Load theme character badges
      if (jsonData['themeCharacterBadges'] != null) {
        final themeBadges = jsonData['themeCharacterBadges'] as Map<String, dynamic>;

        for (final entry in themeBadges.entries) {
          final themeId = entry.key;
          final badgeList = entry.value['badges'] as List<dynamic>?;

          if (badgeList != null) {
            for (final badge in badgeList) {
              final rarityStr = badge['rarity'] ?? 'common';
              badges.add(BadgeConfig(
                badgeId: badge['id'],
                badgeName: badge['name'],
                theme: themeId,
                rarity: _rarityFromString(rarityStr),
                cost: badge['points'] ?? 0,
              ));
            }
          }
        }
      }

      return badges;
    } catch (e) {
      debugPrint('Failed to load badge configs: $e');
      return [];
    }
  }

  BadgeRarity _rarityFromString(String value) {
    return BadgeRarity.values.firstWhere(
      (e) => e.name == value,
      orElse: () => BadgeRarity.common,
    );
  }

  Color _getRarityColor(BadgeRarity rarity) {
    switch (rarity) {
      case BadgeRarity.common:
        return AppColors.rarityCommon;
      case BadgeRarity.uncommon:
        return AppColors.rarityUncommon;
      case BadgeRarity.rare:
        return AppColors.rarityRare;
      case BadgeRarity.epic:
        return AppColors.rarityEpic;
      case BadgeRarity.legendary:
        return AppColors.rarityLegendary;
      case BadgeRarity.mythic:
        return AppColors.rarityMythic;
    }
  }

  String _getRarityName(BadgeRarity rarity) {
    switch (rarity) {
      case BadgeRarity.common:
        return '普通';
      case BadgeRarity.uncommon:
        return '优秀';
      case BadgeRarity.rare:
        return '稀有';
      case BadgeRarity.epic:
        return '史诗';
      case BadgeRarity.legendary:
        return '传奇';
      case BadgeRarity.mythic:
        return '神话';
    }
  }

  List<BadgeConfig> get _filteredBadges {
    if (_selectedTheme == null) return _allBadges;
    return _allBadges.where((b) => b.theme == _selectedTheme).toList();
  }

  int get _unlockedCount => _characterBadges.where((b) => b.unlocked).length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => context.go('/home'),
        ),
        title: const Text(
          '徽章',
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: Column(
        children: [
          // Points and count header
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.diamond, color: Colors.amber, size: 20),
                      const SizedBox(width: AppSpacing.xs),
                      Text(
                        '$_currentPoints',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.amber,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '已解锁: $_unlockedCount/${_allBadges.length}',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white.withOpacity(0.8),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Theme tabs
          TabBar(
            controller: _tabController,
            isScrollable: true,
            indicatorColor: AppColors.primary,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white54,
            tabs: _themeTabs.map((tab) => Tab(text: tab['name'] as String)).toList(),
          ),
          // Badges grid
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: _themeTabs.map((tab) {
                final themeId = tab['id'] as String?;
                final badges = themeId == null
                    ? _allBadges
                    : _allBadges.where((b) => b.theme == themeId).toList();
                return _buildBadgesGrid(badges);
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBadgesGrid(List<BadgeConfig> badges) {
    if (badges.isEmpty) {
      return Center(
        child: Text(
          '暂无徽章',
          style: TextStyle(color: Colors.white.withOpacity(0.5)),
        ),
      );
    }

    // Group by rarity
    final groupedBadges = <BadgeRarity, List<BadgeConfig>>{};
    for (final badge in badges) {
      groupedBadges.putIfAbsent(badge.rarity, () => []).add(badge);
    }

    final sortedRarities = BadgeRarity.values.reversed.toList();
    sortedRarities.removeWhere((r) => !groupedBadges.containsKey(r));

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: sortedRarities.map((rarity) {
        final rarityBadges = groupedBadges[rarity]!;
        return _RaritySection(
          rarity: rarity,
          rarityColor: _getRarityColor(rarity),
          rarityName: _getRarityName(rarity),
          badges: rarityBadges,
          characterBadges: _characterBadges,
          currentPoints: _currentPoints,
          onRedeem: _showRedeemDialog,
        );
      }).toList(),
    );
  }

  void _showRedeemDialog(BadgeConfig config) {
    final canAfford = _currentPoints >= config.cost;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: canAfford
                    ? _getRarityColor(config.rarity).withOpacity(0.2)
                    : Colors.grey.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: _getRarityColor(config.rarity),
                  width: 2,
                ),
              ),
              child: Icon(
                Icons.military_tech,
                color: canAfford ? _getRarityColor(config.rarity) : Colors.grey,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    config.badgeName,
                    style: const TextStyle(color: Colors.white, fontSize: 18),
                  ),
                  Text(
                    '${_getRarityName(config.rarity)} · ${config.cost}积分',
                    style: TextStyle(color: _getRarityColor(config.rarity), fontSize: 14),
                  ),
                ],
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '确认消耗 ${config.cost} 积分兑换此徽章？',
              style: const TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: AppSpacing.md),
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('当前积分:', style: TextStyle(color: Colors.white70)),
                  Text('$_currentPoints', style: const TextStyle(color: Colors.amber)),
                ],
              ),
            ),
            if (!canAfford) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                '积分不足，还需 ${config.cost - _currentPoints} 积分',
                style: const TextStyle(color: AppColors.error, fontSize: 13),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: canAfford ? () => _redeemBadge(ctx, config) : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: canAfford ? AppColors.primary : Colors.grey,
            ),
            child: const Text('确认兑换'),
          ),
        ],
      ),
    );
  }

  Future<void> _redeemBadge(BuildContext dialogContext, BadgeConfig config) async {
    Navigator.pop(dialogContext);

    final charState = context.read<CharacterBloc>().state;
    if (charState is! CharacterLoaded || charState.selectedCharacter == null) return;

    final characterId = charState.selectedCharacter!.id!;
    final db = getIt<LocalDatabase>();

    // Spend points
    await db.database.then((db) => db.update(
      'character_points',
      {'current_points': _currentPoints - config.cost},
      where: 'character_id = ?',
      whereArgs: [characterId],
    ));

    // Add badge
    await db.database.then((db) => db.insert('character_badges', {
      'character_id': characterId,
      'badge_id': config.badgeId,
      'badge_name': config.badgeName,
      'theme': config.theme,
      'rarity': config.rarity.name,
      'unlocked': 1,
      'unlocked_at': DateTime.now().toIso8601String(),
    }));

    // Add history
    await db.database.then((db) => db.insert('points_history', {
      'character_id': characterId,
      'points': -config.cost,
      'reason': '兑换徽章「${config.badgeName}」',
      'created_at': DateTime.now().toIso8601String(),
    }));

    // Reload data
    await _loadData();

    // Show success
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('恭喜解锁「${config.badgeName}」！'),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }
}

class _RaritySection extends StatelessWidget {
  final BadgeRarity rarity;
  final Color rarityColor;
  final String rarityName;
  final List<BadgeConfig> badges;
  final List<Badge> characterBadges;
  final int currentPoints;
  final Function(BadgeConfig) onRedeem;

  const _RaritySection({
    required this.rarity,
    required this.rarityColor,
    required this.rarityName,
    required this.badges,
    required this.characterBadges,
    required this.currentPoints,
    required this.onRedeem,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          child: Row(
            children: [
              Container(
                width: 4,
                height: 20,
                decoration: BoxDecoration(
                  color: rarityColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                rarityName,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: rarityColor,
                ),
              ),
            ],
          ),
        ),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: badges.map((badge) {
            final isUnlocked = characterBadges.any((b) => b.badgeId == badge.badgeId && b.unlocked);
            return _BadgeCard(
              config: badge,
              isUnlocked: isUnlocked,
              onTap: isUnlocked ? null : () => onRedeem(badge),
            );
          }).toList(),
        ),
        const SizedBox(height: AppSpacing.lg),
      ],
    );
  }
}

class _BadgeCard extends StatelessWidget {
  final BadgeConfig config;
  final bool isUnlocked;
  final VoidCallback? onTap;

  const _BadgeCard({
    required this.config,
    required this.isUnlocked,
    this.onTap,
  });

  Color _getRarityColor() {
    switch (config.rarity) {
      case BadgeRarity.common:
        return AppColors.rarityCommon;
      case BadgeRarity.uncommon:
        return AppColors.rarityUncommon;
      case BadgeRarity.rare:
        return AppColors.rarityRare;
      case BadgeRarity.epic:
        return AppColors.rarityEpic;
      case BadgeRarity.legendary:
        return AppColors.rarityLegendary;
      case BadgeRarity.mythic:
        return AppColors.rarityMythic;
    }
  }

  @override
  Widget build(BuildContext context) {
    final rarityColor = _getRarityColor();

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 100,
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: isUnlocked ? Colors.white.withOpacity(0.1) : Colors.grey.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isUnlocked ? rarityColor : Colors.grey.withOpacity(0.3),
            width: 2,
          ),
        ),
        child: Column(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: isUnlocked ? rarityColor.withOpacity(0.2) : Colors.grey.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                isUnlocked ? Icons.military_tech : Icons.lock,
                color: isUnlocked ? rarityColor : Colors.grey,
                size: 28,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              isUnlocked ? config.badgeName : '???',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: isUnlocked ? Colors.white : Colors.grey,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            if (!isUnlocked && config.cost > 0) ...[
              const SizedBox(height: 2),
              Text(
                '${config.cost}',
                style: const TextStyle(
                  fontSize: 10,
                  color: Colors.grey,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
