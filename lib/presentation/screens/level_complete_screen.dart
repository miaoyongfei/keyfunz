import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';

class LevelCompleteScreen extends StatefulWidget {
  final String moduleType;
  final int level;
  final int totalKeys;
  final int correctKeys;
  final int wrongKeys;
  final int charCount;
  final int timeMs;
  final int maxCombo;
  final int score;
  final int? bestScore;
  final int? bestWpm;
  final double? bestAccuracy;
  final bool passed;
  final int failCount;
  final int earnedPoints; // points awarded on completion

  const LevelCompleteScreen({
    super.key,
    required this.moduleType,
    required this.level,
    required this.totalKeys,
    required this.correctKeys,
    required this.wrongKeys,
    required this.charCount,
    required this.timeMs,
    required this.maxCombo,
    required this.score,
    this.bestScore,
    this.bestWpm,
    this.bestAccuracy,
            required this.passed,
            required this.failCount,
            required this.earnedPoints,
          });

  @override
  State<LevelCompleteScreen> createState() => _LevelCompleteScreenState();
}

class _LevelCompleteScreenState extends State<LevelCompleteScreen>
    with TickerProviderStateMixin {
  late AnimationController _scoreController;
  late AnimationController _starController;
  late Animation<int> _scoreAnimation;

  @override
  void initState() {
    super.initState();
    _scoreController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _starController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _scoreAnimation = IntTween(begin: 0, end: widget.score).animate(
      CurvedAnimation(parent: _scoreController, curve: Curves.easeOut),
    );

    _scoreController.forward();
    if (widget.passed) {
      Future.delayed(const Duration(milliseconds: 500), () {
        _starController.forward();
      });
    }
  }

  @override
  void dispose() {
    _scoreController.dispose();
    _starController.dispose();
    super.dispose();
  }

  String _formatTime(int ms) {
    final seconds = (ms / 1000).round();
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  double get _accuracy => widget.totalKeys > 0
      ? (widget.correctKeys / widget.totalKeys) * 100
      : 0.0;

  int get _wpm => widget.timeMs > 0
      ? ((widget.charCount / widget.timeMs) * 60000).round()
      : 0;

  String _getModuleName() {
    switch (widget.moduleType) {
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
      default:
        return widget.moduleType;
    }
  }

  void _retry() {
    context.go('/typing/${widget.moduleType}?level=${widget.level}');
  }

  void _nextLevel() {
    // 最后一关结束后返回主页，不再进入不存在的关卡
    if (_isLastLevel) {
      context.go('/home');
    } else {
      context.go('/typing/${widget.moduleType}?level=${widget.level + 1}');
    }
  }

  bool get _isLastLevel {
    // 各模块的最后一关编号
    const totalLevels = {
      'beginner': 26,
      'english_words': 63,
      'pinyin': 50,
      'poetry': 75,
      'english_essays': 50,
    };
    return (totalLevels[widget.moduleType] ?? 999) <= widget.level;
  }

  void _backToModule() {
    context.go('/home');
  }

  @override
  Widget build(BuildContext context) {

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.enter): widget.passed ? _nextLevel : _retry,
        const SingleActivator(LogicalKeyboardKey.keyR): _retry,
        const SingleActivator(LogicalKeyboardKey.escape): _backToModule,
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          backgroundColor: AppColors.backgroundDark,
          body: SafeArea(
            child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  children: [
                    const SizedBox(height: AppSpacing.xl),
                    // Result header
                    _ResultHeader(
                      passed: widget.passed,
                      score: widget.score,
                      scoreAnimation: _scoreAnimation,
                      starController: _starController,
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    // Stats card
                    _StatsCard(
                      moduleName: _getModuleName(),
                      level: widget.level,
                      totalKeys: widget.totalKeys,
                      correctKeys: widget.correctKeys,
                      wrongKeys: widget.wrongKeys,
                      charCount: widget.charCount,
                      timeStr: _formatTime(widget.timeMs),
                      wpm: _wpm,
                      accuracy: _accuracy,
                      maxCombo: widget.maxCombo,
                      score: widget.score,
                      bestScore: widget.bestScore,
                      bestWpm: widget.bestWpm,
                      bestAccuracy: widget.bestAccuracy,
                      earnedPoints: widget.earnedPoints,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    // Tips section for stuck players
                    if (widget.failCount >= 3 && !widget.passed) ...[
                      _TipsCard(moduleType: widget.moduleType),
                      const SizedBox(height: AppSpacing.md),
                    ],
                  ],
                ),
              ),
            ),
            // Action buttons
            _ActionButtons(
              passed: widget.passed,
              isLastLevel: _isLastLevel,
              onRetry: _retry,
              onNextLevel: _nextLevel,
              onBack: _backToModule,
            ),
          ],
        ),
      ),
        ),
      ),
    );
  }
}

class _ResultHeader extends StatelessWidget {
  final bool passed;
  final int score;
  final Animation<int> scoreAnimation;
  final AnimationController starController;

  const _ResultHeader({
    required this.passed,
    required this.score,
    required this.scoreAnimation,
    required this.starController,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Animated stars
        if (passed)
          AnimatedBuilder(
            animation: starController,
            builder: (context, child) {
              return Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(3, (index) {
                  final delay = index * 0.2;
                  final progress = ((starController.value - delay) / (1 - delay)).clamp(0.0, 1.0);
                  return Transform.scale(
                    scale: progress,
                    child: Opacity(
                      opacity: progress,
                      child: const Icon(
                        Icons.star,
                        color: Colors.amber,
                        size: 48,
                      ),
                    ),
                  );
                }),
              );
            },
          ),
        const SizedBox(height: AppSpacing.md),
        // Result text
        Text(
          passed ? '通关！' : '再接再厉',
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: passed ? AppColors.success : Colors.orange,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        // Score
        AnimatedBuilder(
          animation: scoreAnimation,
          builder: (context, child) {
            return Text(
              '${scoreAnimation.value}',
              style: TextStyle(
                fontSize: 72,
                fontWeight: FontWeight.bold,
                color: passed ? AppColors.primary : Colors.orange,
              ),
            );
          },
        ),
        Text(
          '得分',
          style: TextStyle(
            fontSize: 16,
            color: Colors.white.withOpacity(0.6),
          ),
        ),
      ],
    );
  }
}

class _StatsCard extends StatelessWidget {
  final String moduleName;
  final int level;
  final int totalKeys;
  final int correctKeys;
  final int wrongKeys;
  final int charCount;
  final String timeStr;
  final int wpm;
  final double accuracy;
  final int maxCombo;
  final int score;
  final int earnedPoints;
  final int? bestScore;
  final int? bestWpm;
  final double? bestAccuracy;

  const _StatsCard({
    required this.moduleName,
    required this.level,
    required this.totalKeys,
    required this.correctKeys,
    required this.wrongKeys,
    required this.charCount,
    required this.timeStr,
    required this.wpm,
    required this.accuracy,
    required this.maxCombo,
    required this.score,
    required this.earnedPoints,
    this.bestScore,
    this.bestWpm,
    this.bestAccuracy,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Module and level header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  moduleName,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                '第${level + 1}关',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.7),
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          const Divider(color: Colors.white12),
          const SizedBox(height: AppSpacing.md),
          // Stats grid
          Row(
            children: [
              Expanded(
                child: _StatItem(
                  label: '总键数',
                  value: '$totalKeys',
                  subLabel: '正确$correctKeys / 错误$wrongKeys',
                ),
              ),
              Expanded(
                child: _StatItem(
                  label: '字数',
                  value: '$charCount',
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: _StatItem(
                  label: '耗时',
                  value: timeStr,
                ),
              ),
              Expanded(
                child: _StatItem(
                  label: '速度',
                  value: '$wpm WPM',
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: _StatItem(
                  label: '准确率',
                  value: '${accuracy.toStringAsFixed(1)}%',
                  highlight: accuracy >= 95,
                ),
              ),
              Expanded(
                child: _StatItem(
                  label: '最高连击',
                  value: '$maxCombo',
                ),
              ),
            ],
          ),
          // Earned points breakdown
          if (score > 0) ...[
            const SizedBox(height: AppSpacing.md),
            const Divider(color: Colors.white12),
            const SizedBox(height: AppSpacing.sm),
            _PointsBreakdown(score: score, earnedPoints: earnedPoints),
          ],
          // Best comparison
          if (bestScore != null || bestWpm != null || bestAccuracy != null) ...[
            const SizedBox(height: AppSpacing.md),
            const Divider(color: Colors.white12),
            const SizedBox(height: AppSpacing.sm),
            Text(
              '历史最佳',
              style: TextStyle(
                fontSize: 12,
                color: Colors.white.withOpacity(0.5),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                if (bestScore != null)
                  Expanded(
                    child: _BestItem(
                      label: '分数',
                      value: '$bestScore',
                      current: score,
                      best: bestScore!,
                    ),
                  ),
                if (bestWpm != null)
                  Expanded(
                    child: _BestItem(
                      label: '速度',
                      value: '$bestWpm',
                      current: wpm,
                      best: bestWpm!,
                    ),
                  ),
                if (bestAccuracy != null)
                  Expanded(
                    child: _BestItem(
                      label: '准确率',
                      value: '${bestAccuracy!.toStringAsFixed(1)}%',
                      current: accuracy,
                      best: bestAccuracy!,
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final String? subLabel;
  final bool highlight;

  const _StatItem({
    required this.label,
    required this.value,
    this.subLabel,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.white.withOpacity(0.5),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: highlight ? AppColors.success : Colors.white,
          ),
        ),
        if (subLabel != null) ...[
          const SizedBox(height: 2),
          Text(
            subLabel!,
            style: TextStyle(
              fontSize: 11,
              color: Colors.white.withOpacity(0.4),
            ),
          ),
        ],
      ],
    );
  }
}

class _PointsBreakdown extends StatelessWidget {
  final int score;
  final int earnedPoints;

  const _PointsBreakdown({required this.score, required this.earnedPoints});

  @override
  Widget build(BuildContext context) {
    // score = baseScore + speedBonus + accuracyBonus
    // baseScore = correctChars * 10
    // speedBonus = (wpm * 2).clamp(0, 200)
    // accuracyBonus = (accuracy * 2).round()
    // earnedPoints = accuracy >= 80 ? (score / 10).round() : 0
    final baseScore = score - (earnedPoints > 0 ? (earnedPoints * 10) : 0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              earnedPoints > 0 ? '+$earnedPoints 积分' : '未达标',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: earnedPoints > 0 ? AppColors.success : Colors.orange,
              ),
            ),
            Text(
              '=$earnedPoints积分 = 得分$score÷10',
              style: TextStyle(
                fontSize: 11,
                color: Colors.white.withOpacity(0.4),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          '通关准确率≥80%才可获得积分',
          style: TextStyle(
            fontSize: 10,
            color: Colors.white.withOpacity(0.3),
          ),
        ),
      ],
    );
  }
}

class _BestItem extends StatelessWidget {
  final String label;
  final String value;
  final num current;
  final num best;

  const _BestItem({
    required this.label,
    required this.value,
    required this.current,
    required this.best,
  });

  bool get isNewBest => current > best;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isNewBest ? AppColors.success.withOpacity(0.2) : Colors.transparent,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.white.withOpacity(0.5),
                ),
              ),
              Text(
                value,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: isNewBest ? AppColors.success : Colors.white70,
                ),
              ),
            ],
          ),
          if (isNewBest) ...[
            const SizedBox(width: 4),
            const Icon(
              Icons.arrow_upward,
              size: 12,
              color: AppColors.success,
            ),
          ],
        ],
      ),
    );
  }
}

class _TipsCard extends StatelessWidget {
  final String moduleType;

  const _TipsCard({required this.moduleType});

  String _getTip() {
    switch (moduleType) {
      case 'beginner':
        return '入门阶段最重要的是熟悉键盘位置，不要着急提高速度。先把每个键的位置记牢，形成肌肉记忆。';
      case 'english_words':
        return '背单词时，可以尝试"看到英文想中文"的方式输入，而不是在脑子里先读出来再输入。';
      case 'pinyin':
        return '拼音打字时，注意声调的位置。虽然应用不验证声调，但声调能帮你区分易混淆的音节。';
      case 'poetry':
        return '古诗词打字时，尝试理解诗词的意思来帮助记忆句子的顺序，这样输入会更流畅。';
      case 'english_essays':
        return '英语美文阅读时，注意整句的意思，不要逐字输入。理解句子结构可以大幅提高速度。';
      default:
        return '多练习是关键！每次练习后注意总结自己的薄弱点，针对性地加强练习。';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Colors.orange.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.orange.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.lightbulb, color: Colors.orange, size: 20),
              const SizedBox(width: AppSpacing.xs),
              const Text(
                '打字技巧',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.orange,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            _getTip(),
            style: TextStyle(
              fontSize: 13,
              color: Colors.white.withOpacity(0.8),
              height: 1.4,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    // TODO: Lower difficulty option
                  },
                  icon: const Icon(Icons.trending_down, size: 16),
                  label: const Text('降低难度'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.orange,
                    side: const BorderSide(color: Colors.orange),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ActionButtons extends StatelessWidget {
  final bool passed;
  final bool isLastLevel;
  final VoidCallback onRetry;
  final VoidCallback onNextLevel;
  final VoidCallback onBack;

  const _ActionButtons({
    required this.passed,
    required this.isLastLevel,
    required this.onRetry,
    required this.onNextLevel,
    required this.onBack,
  });

  String get _nextButtonText {
    if (!passed) return '重新挑战 (R)';
    if (isLastLevel) return '返回主页 (Enter)';
    return '下一关 (Enter)';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (passed) ...[
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: onNextLevel,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: Text(
                    _nextButtonText,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: onBack,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      side: BorderSide(color: Colors.white.withOpacity(0.3)),
                    ),
                    child: Text(
                      '返回 (Esc)',
                      style: TextStyle(color: Colors.white.withOpacity(0.8)),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: ElevatedButton(
                    onPressed: onRetry,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: passed ? Colors.orange : AppColors.primary,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: Text(
                      passed ? '重玩本关 (R)' : '重新挑战 (R)',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
