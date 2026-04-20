import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:get_it/get_it.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../data/datasources/local_database.dart';
import '../../domain/entities/progress.dart';
import '../blocs/character/character_bloc.dart';
import '../blocs/character/character_state.dart';

class LevelListScreen extends StatefulWidget {
  final String moduleType;

  const LevelListScreen({super.key, required this.moduleType});

  @override
  State<LevelListScreen> createState() => _LevelListScreenState();
}

class _LevelListScreenState extends State<LevelListScreen> {
  List<_LevelInfo> _levels = [];
  Map<int, Progress> _progressMap = {};
  bool _loading = true;

  // Module display metadata
  static const _moduleMeta = {
    'beginner':      _ModuleMeta('入门',        Icons.keyboard,        [Color(0xFF667EEA), Color(0xFF764BA2)], 12),
    'english_words': _ModuleMeta('英语单词',    Icons.translate,        [Color(0xFF11998E), Color(0xFF38EF7D)], 355),
    'pinyin':        _ModuleMeta('拼音',         Icons.record_voice_over,[Color(0xFFFC466B), Color(0xFF3F5EFB)], 50),
    'poetry':        _ModuleMeta('古诗',         Icons.auto_stories,     [Color(0xFFF093FB), Color(0xFFF5576C)], 75),
    'english_essays':_ModuleMeta('英语美文',     Icons.menu_book,        [Color(0xFF4FACFE), Color(0xFF00F2FE)], 50),
  };

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final charState = context.read<CharacterBloc>().state;
    if (charState is! CharacterLoaded || charState.selectedCharacter == null) {
      setState(() => _loading = false);
      return;
    }
    final characterId = charState.selectedCharacter!.id!;

    // Load level info from JSON
    final levels = await _loadLevels();
    // Load progress from DB
    final progress = await _loadProgress(characterId);

    setState(() {
      _levels = levels;
      _progressMap = progress;
      _loading = false;
    });
  }

  Future<List<_LevelInfo>> _loadLevels() async {
    final assetPath = _getAssetPath(widget.moduleType);
    if (assetPath == null) return [];

    try {
      final jsonStr = await DefaultAssetBundle.of(context).loadString(assetPath);
      final json = jsonDecode(jsonStr);
      return _parseLevels(json, widget.moduleType);
    } catch (e) {
      return [];
    }
  }

  String? _getAssetPath(String moduleType) {
    switch (moduleType) {
      case 'beginner':       return 'assets/data/keyboard_keys.json';
      case 'english_words':  return 'assets/data/english_words.json';
      case 'pinyin':        return 'assets/data/pinyin.json';
      case 'poetry':        return 'assets/data/poetry.json';
      case 'english_essays':return 'assets/data/english_essays.json';
      default:              return null;
    }
  }

  List<_LevelInfo> _parseLevels(dynamic json, String moduleType) {
    switch (moduleType) {
      case 'beginner': {
        final levels = json['levels'] as List;
        return levels.map((l) => _LevelInfo(
          id: l['id'] as int,
          name: l['name'] as String,
          description: l['description'] as String,
          keys: List<String>.from(l['keys'] ?? []),
        )).toList();
      }
      case 'english_words': {
        final grades = json['grades'] as List;
        final result = <_LevelInfo>[];
        for (final grade in grades) {
          final gradeLevels = grade['levels'] as List;
          for (final lvl in gradeLevels) {
            result.add(_LevelInfo(
              id: lvl['id'] as int,
              name: lvl['name'] as String,
              description: '${grade['name']}',
              keys: [],
            ));
          }
        }
        return result;
      }
      case 'pinyin': {
        final levels = json['levels'] as List;
        return levels.map((l) => _LevelInfo(
          id: l['id'] as int,
          name: l['name'] as String,
          description: l['description'] as String,
          keys: [],
        )).toList();
      }
      case 'poetry': {
        final poems = json['poems'] as List;
        return poems.map((p) => _LevelInfo(
          id: p['id'] as int,
          name: p['title'] as String,
          description: '${p['author']}·${p['dynasty']} ${p['charCount']}字',
          keys: [],
        )).toList();
      }
      case 'english_essays': {
        final essays = json['levels'] as List? ?? json['essays'] as List? ?? [];
        return essays.map((e) => _LevelInfo(
          id: e['id'] as int,
          name: e['name'] as String? ?? e['title'] as String? ?? 'Essay',
          description: e['description'] as String? ?? '',
          keys: [],
        )).toList();
      }
      default:
        return [];
    }
  }

  Future<Map<int, Progress>> _loadProgress(int characterId) async {
    final db = await GetIt.instance<LocalDatabase>().database;
    final maps = await db.query(
      'progress',
      where: 'character_id = ? AND module_type = ?',
      whereArgs: [characterId, widget.moduleType],
    );
    final result = <int, Progress>{};
    for (final map in maps) {
      final p = Progress(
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
      );
      result[p.level] = p;
    }
    return result;
  }

  bool _isUnlocked(int level, Map<int, Progress> progressMap) {
    if (level == 1) return true; // Level 1 always unlocked
    final prev = progressMap[level - 1];
    return prev != null && prev.completed == 1;
  }

  @override
  Widget build(BuildContext context) {
    final meta = _moduleMeta[widget.moduleType] ??
        _ModuleMeta(widget.moduleType, Icons.star, [Colors.grey, Colors.grey], 0);

    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: meta.gradient,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                        onPressed: () => context.go('/home'),
                      ),
                      Icon(meta.icon, color: Colors.white, size: 28),
                      const SizedBox(width: 12),
                      Text(
                        meta.name,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '共 ${_levels.length} 关',
                    style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 14),
                  ),
                ],
              ),
            ),

            // Level grid
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                  : _levels.isEmpty
                      ? Center(
                          child: Text(
                            '无法加载关卡数据',
                            style: TextStyle(color: Colors.white.withOpacity(0.6)),
                          ),
                        )
                      : GridView.builder(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: 1.0,
                          ),
                          itemCount: _levels.length,
                          itemBuilder: (context, index) {
                            final level = _levels[index];
                            final progress = _progressMap[level.id];
                            final unlocked = _isUnlocked(level.id, _progressMap);
                            final completed = progress?.completed == 1;
                            final bestScore = progress?.bestScore ?? 0;
                            final bestAccuracy = progress?.bestAccuracy ?? 0.0;

                            return _LevelCard(
                              levelId: level.id,
                              name: level.name,
                              description: level.description,
                              unlocked: unlocked,
                              completed: completed,
                              bestScore: bestScore,
                              bestAccuracy: bestAccuracy,
                              onTap: unlocked
                                  ? () => context.go('/typing/${widget.moduleType}?level=${level.id}')
                                  : null,
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LevelInfo {
  final int id;
  final String name;
  final String description;
  final List<String> keys;
  const _LevelInfo({
    required this.id,
    required this.name,
    required this.description,
    required this.keys,
  });
}

class _ModuleMeta {
  final String name;
  final IconData icon;
  final List<Color> gradient;
  final int totalLevels;
  const _ModuleMeta(this.name, this.icon, this.gradient, this.totalLevels);
}

class _LevelCard extends StatelessWidget {
  final int levelId;
  final String name;
  final String description;
  final bool unlocked;
  final bool completed;
  final int bestScore;
  final double bestAccuracy;
  final VoidCallback? onTap;

  const _LevelCard({
    required this.levelId,
    required this.name,
    required this.description,
    required this.unlocked,
    required this.completed,
    required this.bestScore,
    required this.bestAccuracy,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final Color bgColor;
    final Color textColor;
    final IconData? statusIcon;
    final Color? statusColor;

    if (completed) {
      bgColor = const Color(0xFF1B5E20);
      textColor = Colors.white;
      statusIcon = Icons.check_circle;
      statusColor = const Color(0xFF4CAF50);
    } else if (unlocked) {
      bgColor = const Color(0xFF1A237E);
      textColor = Colors.white;
      statusIcon = Icons.play_circle_filled;
      statusColor = const Color(0xFF64B5F6);
    } else {
      bgColor = const Color(0xFF37474F);
      textColor = Colors.white54;
      statusIcon = Icons.lock;
      statusColor = Colors.white38;
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
          border: completed
              ? Border.all(color: const Color(0xFF4CAF50), width: 2)
              : null,
        ),
        child: Stack(
          children: [
            // Background number
            Positioned(
              right: -4,
              bottom: -4,
              child: Text(
                '$levelId',
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  color: Colors.white.withOpacity(0.06),
                ),
              ),
            ),
            // Content
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Status icon
                  if (statusIcon != null)
                    Icon(statusIcon, color: statusColor, size: 20),
                  const Spacer(),
                  // Level name
                  Text(
                    name,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (description.isNotEmpty)
                    Text(
                      description,
                      style: TextStyle(
                        fontSize: 10,
                        color: textColor.withOpacity(0.7),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  // Best score (only for completed/unlocked)
                  if (unlocked && bestScore > 0)
                    Text(
                      '最高分 $bestScore',
                      style: TextStyle(
                        fontSize: 9,
                        color: textColor.withOpacity(0.6),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
