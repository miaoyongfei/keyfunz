import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/di/injection.dart';
import '../../data/datasources/local_database.dart';
import '../../domain/entities/points.dart';
import '../blocs/character/character_bloc.dart';
import '../blocs/character/character_state.dart';

class PointsScreen extends StatefulWidget {
  const PointsScreen({super.key});

  @override
  State<PointsScreen> createState() => _PointsScreenState();
}

class _PointsScreenState extends State<PointsScreen> {
  CharacterPoints? _points;
  List<PointsHistory> _history = [];
  bool _rulesExpanded = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final charState = context.read<CharacterBloc>().state;
    if (charState is CharacterLoaded && charState.selectedCharacter != null) {
      final characterId = charState.selectedCharacter!.id!;
      final db = getIt<LocalDatabase>();

      // Load points
      final pointsMaps = await db.database.then((db) => db.query(
        'character_points',
        where: 'character_id = ?',
        whereArgs: [characterId],
      ));

      CharacterPoints? points;
      if (pointsMaps.isNotEmpty) {
        points = CharacterPoints(
          id: pointsMaps.first['id'] as int,
          characterId: pointsMaps.first['character_id'] as int,
          totalPoints: pointsMaps.first['total_points'] as int,
          currentPoints: pointsMaps.first['current_points'] as int,
          totalBadges: pointsMaps.first['total_badges'] as int,
          updatedAt: DateTime.parse(pointsMaps.first['updated_at'] as String),
        );
      }

      // Load history
      final historyMaps = await db.database.then((db) => db.query(
        'points_history',
        where: 'character_id = ?',
        whereArgs: [characterId],
        orderBy: 'created_at DESC',
        limit: 50,
      ));

      final history = historyMaps.map((map) => PointsHistory(
        id: map['id'] as int,
        characterId: map['character_id'] as int,
        points: map['points'] as int,
        reason: map['reason'] as String,
        sourceType: map['source_type'] as String?,
        sourceId: map['source_id'] as String?,
        createdAt: DateTime.parse(map['created_at'] as String),
      )).toList();

      setState(() {
        _points = points;
        _history = history;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final charState = context.read<CharacterBloc>().state;
    final character = charState is CharacterLoaded ? charState.selectedCharacter : null;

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
          '积分',
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: Column(
        children: [
          // Character header
          if (character != null)
            _CharacterHeader(character: character),
          // Points card
          _PointsCard(
            currentPoints: _points?.currentPoints ?? 0,
            totalPoints: _points?.totalPoints ?? 0,
            spentOnBadges: (_points?.totalPoints ?? 0) - (_points?.currentPoints ?? 0),
          ),
          // History header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
            child: Row(
              children: [
                Text(
                  '积分来源',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.white.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          ),
          // History list
          Expanded(
            child: _history.isEmpty
                ? _EmptyHistory()
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                    itemCount: _history.length,
                    itemBuilder: (context, index) {
                      return _HistoryItem(history: _history[index]);
                    },
                  ),
          ),
          // Rules accordion
          _RulesAccordion(
            expanded: _rulesExpanded,
            onToggle: () {
              setState(() => _rulesExpanded = !_rulesExpanded);
            },
          ),
        ],
      ),
    );
  }
}

class _CharacterHeader extends StatelessWidget {
  final dynamic character;

  const _CharacterHeader({required this.character});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.primary, AppColors.primaryLight],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Center(
              child: Text(
                character.name.isNotEmpty ? character.name[0].toUpperCase() : '?',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                character.name,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              if (character.title != null)
                Text(
                  character.title!,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white.withOpacity(0.7),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PointsCard extends StatelessWidget {
  final int currentPoints;
  final int totalPoints;
  final int spentOnBadges;

  const _PointsCard({
    required this.currentPoints,
    required this.totalPoints,
    required this.spentOnBadges,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.primaryDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          const Icon(
            Icons.diamond,
            size: 48,
            color: Colors.white,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            '$currentPoints',
            style: const TextStyle(
              fontSize: 48,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const Text(
            '当前可用积分',
            style: TextStyle(
              fontSize: 14,
              color: Colors.white70,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _StatColumn(label: '总积分', value: '$totalPoints'),
              Container(
                width: 1,
                height: 40,
                color: Colors.white30,
              ),
              _StatColumn(label: '已兑换', value: '$spentOnBadges'),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatColumn extends StatelessWidget {
  final String label;
  final String value;

  const _StatColumn({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.white70,
          ),
        ),
      ],
    );
  }
}

class _HistoryItem extends StatelessWidget {
  final PointsHistory history;

  const _HistoryItem({required this.history});

  @override
  Widget build(BuildContext context) {
    final isPositive = history.points > 0;
    final timeStr = _formatTime(history.createdAt);

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: (isPositive ? AppColors.success : AppColors.error).withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(
              isPositive ? Icons.add : Icons.remove,
              color: isPositive ? AppColors.success : AppColors.error,
              size: 20,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  history.reason,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
                Text(
                  timeStr,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white.withOpacity(0.5),
                  ),
                ),
              ],
            ),
          ),
          Text(
            '${isPositive ? '+' : ''}${history.points}',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: isPositive ? AppColors.success : AppColors.error,
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final diff = now.difference(time);
    if (diff.inMinutes < 1) return '刚刚';
    if (diff.inMinutes < 60) return '${diff.inMinutes}分钟前';
    if (diff.inHours < 24) return '${diff.inHours}小时前';
    if (diff.inDays < 7) return '${diff.inDays}天前';
    return '${time.month}/${time.day} ${time.hour}:${time.minute.toString().padLeft(2, '0')}';
  }
}

class _EmptyHistory extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.history,
            size: 64,
            color: Colors.white.withOpacity(0.3),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            '暂无积分记录',
            style: TextStyle(
              fontSize: 16,
              color: Colors.white.withOpacity(0.5),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            '通关关卡即可获得积分',
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withOpacity(0.3),
            ),
          ),
        ],
      ),
    );
  }
}

class _RulesAccordion extends StatelessWidget {
  final bool expanded;
  final VoidCallback onToggle;

  const _RulesAccordion({
    required this.expanded,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          ListTile(
            title: const Text(
              '积分规则',
              style: TextStyle(color: Colors.white),
            ),
            trailing: Icon(
              expanded ? Icons.expand_less : Icons.expand_more,
              color: Colors.white54,
            ),
            onTap: onToggle,
          ),
          if (expanded)
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _RuleSection(
                    title: '首次通关积分',
                    rules: const [
                      '入门关卡: 50分',
                      '英语单词: 100-220分',
                      '拼音关卡: 80分',
                      '英语美文: 200分',
                      '古诗词: 150分',
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _RuleSection(
                    title: '额外奖励',
                    rules: const [
                      '突破个人纪录: +10分',
                      '满分通关(100分): +20分',
                      '零失误(100%准确率): +10分',
                      '一击通关: +100分',
                      '连胜激励(连续3关): +50分',
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _RuleSection(
                    title: '重复挑战',
                    rules: const [
                      '第2次及以上通关: 10%基础积分',
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _RuleSection extends StatelessWidget {
  final String title;
  final List<String> rules;

  const _RuleSection({required this.title, required this.rules});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.white.withOpacity(0.8),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        ...rules.map((rule) => Padding(
          padding: const EdgeInsets.only(left: AppSpacing.md, top: 2),
          child: Text(
            '• $rule',
            style: TextStyle(
              fontSize: 13,
              color: Colors.white.withOpacity(0.6),
            ),
          ),
        )),
      ],
    );
  }
}
