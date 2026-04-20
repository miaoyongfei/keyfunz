import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/di/injection.dart';
import '../../data/datasources/local_database.dart';
import '../../domain/entities/progress.dart';
import '../blocs/character/character_bloc.dart';
import '../blocs/character/character_state.dart';

class CharacterStatsScreen extends StatefulWidget {
  const CharacterStatsScreen({super.key});

  @override
  State<CharacterStatsScreen> createState() => _CharacterStatsScreenState();
}

class _CharacterStatsScreenState extends State<CharacterStatsScreen> {
  String? _selectedModule;
  bool _showCompletedOnly = false;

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
          '角色统计',
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: BlocBuilder<CharacterBloc, CharacterState>(
        builder: (context, state) {
          if (state is! CharacterLoaded || state.selectedCharacter == null) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }

          final character = state.selectedCharacter!;

          return FutureBuilder<List<Progress>>(
            future: _loadProgress(character.id!),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                );
              }

              final progressList = snapshot.data!;
              final filteredList = _filterProgress(progressList);
              final totals = _calculateTotals(progressList);

              return Column(
                children: [
                  // Character info header
                  _CharacterHeader(character: character),
                  // Stats summary
                  _StatsSummary(totals: totals),
                  // Filter bar
                  _FilterBar(
                    selectedModule: _selectedModule,
                    showCompletedOnly: _showCompletedOnly,
                    onModuleChanged: (module) {
                      setState(() => _selectedModule = module);
                    },
                    onCompletedChanged: (value) {
                      setState(() => _showCompletedOnly = value);
                    },
                  ),
                  // Progress list
                  Expanded(
                    child: filteredList.isEmpty
                        ? _EmptyState()
                        : ListView.builder(
                            padding: const EdgeInsets.all(AppSpacing.md),
                            itemCount: filteredList.length,
                            itemBuilder: (context, index) {
                              return _ProgressCard(progress: filteredList[index]);
                            },
                          ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Future<List<Progress>> _loadProgress(int characterId) async {
    final db = await getIt<LocalDatabase>().database;
    final maps = await db.query(
      'progress',
      where: 'character_id = ?',
      whereArgs: [characterId],
    );
    return maps.map((map) => Progress(
      id: map['id'] as int,
      characterId: map['character_id'] as int,
      moduleType: map['module_type'] as String,
      level: map['level'] as int,
      unlocked: map['unlocked'] as int,
      completed: map['completed'] as int,
      bestScore: map['best_score'] as int,
      bestWpm: map['best_wpm'] as int,
      bestAccuracy: (map['best_accuracy'] as num).toDouble(),
      totalKeyCount: map['total_key_count'] as int,
      totalCharCount: map['total_char_count'] as int,
      totalTimeMs: map['total_time_ms'] as int,
      attemptCount: map['attempt_count'] as int,
      updatedAt: DateTime.parse(map['updated_at'] as String),
    )).toList();
  }

  List<Progress> _filterProgress(List<Progress> list) {
    return list.where((p) {
      if (_selectedModule != null && p.moduleType != _selectedModule) {
        return false;
      }
      if (_showCompletedOnly && p.completed == 0) {
        return false;
      }
      return true;
    }).toList();
  }

  Map<String, dynamic> _calculateTotals(List<Progress> list) {
    int totalKeys = 0;
    int totalChars = 0;
    int totalTimeMs = 0;
    int totalWpm = 0;
    int wpmCount = 0;
    double totalAccuracy = 0;
    int accuracyCount = 0;
    int completedCount = 0;

    for (final p in list) {
      totalKeys += p.totalKeyCount;
      totalChars += p.totalCharCount;
      totalTimeMs += p.totalTimeMs;
      if (p.bestWpm > 0) {
        totalWpm += p.bestWpm;
        wpmCount++;
      }
      if (p.bestAccuracy > 0) {
        totalAccuracy += p.bestAccuracy;
        accuracyCount++;
      }
      if (p.completed == 1) {
        completedCount++;
      }
    }

    return {
      'totalKeys': totalKeys,
      'totalChars': totalChars,
      'totalTimeMs': totalTimeMs,
      'avgWpm': wpmCount > 0 ? (totalWpm / wpmCount).round() : 0,
      'avgAccuracy': accuracyCount > 0 ? (totalAccuracy / accuracyCount) : 0.0,
      'completedCount': completedCount,
      'totalCount': list.length,
    };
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
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.primary, AppColors.primaryLight],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Center(
              child: Text(
                character.name.isNotEmpty ? character.name[0].toUpperCase() : '?',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  character.name,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                if (character.title != null)
                  Text(
                    character.title!,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white.withOpacity(0.7),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatsSummary extends StatelessWidget {
  final Map<String, dynamic> totals;

  const _StatsSummary({required this.totals});

  @override
  Widget build(BuildContext context) {
    final timeStr = _formatDuration(totals['totalTimeMs'] as int);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: _StatItem(label: '累计键数', value: '${totals['totalKeys']}')),
              Expanded(child: _StatItem(label: '累计字数', value: '${totals['totalChars']}')),
              Expanded(child: _StatItem(label: '累计耗时', value: timeStr)),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(child: _StatItem(label: '平均速度', value: '${totals['avgWpm']} WPM')),
              Expanded(child: _StatItem(label: '平均准确率', value: '${(totals['avgAccuracy'] as double).toStringAsFixed(1)}%')),
              Expanded(child: _StatItem(label: '通关关卡', value: '${totals['completedCount']}/${totals['totalCount']}')),
            ],
          ),
        ],
      ),
    );
  }

  String _formatDuration(int ms) {
    if (ms == 0) return '0秒';
    final hours = ms ~/ 3600000;
    final minutes = (ms % 3600000) ~/ 60000;
    if (hours > 0) {
      return '$hours小时$minutes分';
    }
    return '$minutes分钟';
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;

  const _StatItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.white.withOpacity(0.7),
          ),
        ),
      ],
    );
  }
}

class _FilterBar extends StatelessWidget {
  final String? selectedModule;
  final bool showCompletedOnly;
  final ValueChanged<String?> onModuleChanged;
  final ValueChanged<bool> onCompletedChanged;

  const _FilterBar({
    required this.selectedModule,
    required this.showCompletedOnly,
    required this.onModuleChanged,
    required this.onCompletedChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _FilterChip(
                    label: '全部',
                    isSelected: selectedModule == null,
                    onTap: () => onModuleChanged(null),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  _FilterChip(
                    label: '入门',
                    isSelected: selectedModule == 'beginner',
                    onTap: () => onModuleChanged('beginner'),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  _FilterChip(
                    label: '英语单词',
                    isSelected: selectedModule == 'english_words',
                    onTap: () => onModuleChanged('english_words'),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  _FilterChip(
                    label: '拼音',
                    isSelected: selectedModule == 'pinyin',
                    onTap: () => onModuleChanged('pinyin'),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  _FilterChip(
                    label: '古诗',
                    isSelected: selectedModule == 'poetry',
                    onTap: () => onModuleChanged('poetry'),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  _FilterChip(
                    label: '英语美文',
                    isSelected: selectedModule == 'essay',
                    onTap: () => onModuleChanged('essay'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          FilterChip(
            label: const Text('只看通关', style: TextStyle(fontSize: 12)),
            selected: showCompletedOnly,
            onSelected: onCompletedChanged,
            selectedColor: AppColors.primary.withOpacity(0.3),
            checkmarkColor: AppColors.primary,
            side: BorderSide(color: Colors.white.withOpacity(0.3)),
            labelStyle: TextStyle(color: Colors.white.withOpacity(0.8)),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.white.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppColors.primary : Colors.white.withOpacity(0.3),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: isSelected ? Colors.white : Colors.white.withOpacity(0.7),
          ),
        ),
      ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  final Progress progress;

  const _ProgressCard({required this.progress});

  @override
  Widget build(BuildContext context) {
    final isCompleted = progress.completed == 1;
    final moduleName = _getModuleName(progress.moduleType);

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border(
          left: BorderSide(
            color: isCompleted ? AppColors.success : Colors.blue,
            width: 4,
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      moduleName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: isCompleted ? AppColors.success.withOpacity(0.2) : Colors.blue.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        isCompleted ? '✓ 已通关' : '○ 未通关',
                        style: TextStyle(
                          fontSize: 11,
                          color: isCompleted ? AppColors.success : Colors.blue,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  '第${progress.level}关',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.white.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                children: [
                  if (progress.bestScore > 0) ...[
                    Text(
                      '${progress.bestScore}分',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.amber,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                  ],
                  if (progress.bestWpm > 0)
                    Text(
                      '${progress.bestWpm} WPM',
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.primary,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                '尝试${progress.attemptCount}次',
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.white.withOpacity(0.5),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _getModuleName(String moduleType) {
    switch (moduleType) {
      case 'beginner':
        return '入门';
      case 'english_words':
        return '英语单词';
      case 'pinyin':
        return '拼音';
      case 'poetry':
        return '古诗';
      case 'english_essays':
        return '英语美文';
      case 'frog_game':
        return '青蛙过河';
      case 'shooting_game':
        return '射击游戏';
      default:
        return moduleType;
    }
  }
}

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.bar_chart,
            size: 64,
            color: Colors.white.withOpacity(0.3),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            '暂无数据',
            style: TextStyle(
              fontSize: 16,
              color: Colors.white.withOpacity(0.5),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            '开始练习后会显示统计数据',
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
