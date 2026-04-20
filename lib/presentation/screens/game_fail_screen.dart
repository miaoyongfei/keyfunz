import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';

class GameFailScreen extends StatelessWidget {
  final String moduleType;
  final int score;
  final int maxCombo;
  final int survivalTimeMs;
  final String difficulty;

  const GameFailScreen({
    super.key,
    required this.moduleType,
    required this.score,
    required this.maxCombo,
    required this.survivalTimeMs,
    required this.difficulty,
  });

  String _formatTime(int ms) {
    final seconds = (ms / 1000).round();
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    if (minutes > 0) {
      return '$minutes分$remainingSeconds秒';
    }
    return '$remainingSeconds秒';
  }

  String _getDifficultyLabel() {
    switch (difficulty) {
      case 'easy':
        return '简单';
      case 'hard':
        return '困难';
      case 'hell':
        return '地狱';
      default:
        return difficulty;
    }
  }

  String _getDifficultyColor() {
    switch (difficulty) {
      case 'easy':
        return '#4CAF50';
      case 'hard':
        return '#FF9800';
      case 'hell':
        return '#F44336';
      default:
        return '#9E9E9E';
    }
  }

  void _retryGame(BuildContext context) {
    context.go('/game/play');
  }

  void _backToModule(BuildContext context) {
    context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.red.shade900.withOpacity(0.8),
              Colors.red.shade800.withOpacity(0.6),
              AppColors.backgroundDark,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const Spacer(),
              // Failure icon
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(50),
                  border: Border.all(
                    color: Colors.red.withOpacity(0.5),
                    width: 3,
                  ),
                ),
                child: const Icon(
                  Icons.heart_broken,
                  color: Colors.red,
                  size: 50,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              // Title
              const Text(
                '游戏失败',
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'HP耗尽，继续努力！',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.white.withOpacity(0.7),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              // Stats card
              Container(
                margin: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.1),
                  ),
                ),
                child: Column(
                  children: [
                    _StatRow(
                      icon: Icons.flash_on,
                      label: '本次得分',
                      value: '$score',
                      valueColor: Colors.amber,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    const Divider(color: Colors.white12),
                    const SizedBox(height: AppSpacing.md),
                    _StatRow(
                      icon: Icons.local_fire_department,
                      label: '最高连击',
                      value: '$maxCombo',
                      valueColor: Colors.orange,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    const Divider(color: Colors.white12),
                    const SizedBox(height: AppSpacing.md),
                    _StatRow(
                      icon: Icons.timer,
                      label: '存活时间',
                      value: _formatTime(survivalTimeMs),
                      valueColor: Colors.lightBlue,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    const Divider(color: Colors.white12),
                    const SizedBox(height: AppSpacing.md),
                    _StatRow(
                      icon: Icons.speed,
                      label: '难度',
                      value: _getDifficultyLabel(),
                      valueColor: _parseColor(_getDifficultyColor()),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              // Action buttons
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () => _retryGame(context),
                        icon: const Icon(Icons.refresh),
                        label: const Text('重新挑战'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: () => _backToModule(context),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: BorderSide(color: Colors.white.withOpacity(0.3)),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('返回模块'),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
            ],
          ),
        ),
      ),
    );
  }

  Color _parseColor(String hex) {
    final hexCode = hex.replaceAll('#', '');
    return Color(int.parse('FF$hexCode', radix: 16));
  }
}

class _StatRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color valueColor;

  const _StatRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: valueColor.withOpacity(0.2),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            icon,
            color: valueColor,
            size: 20,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withOpacity(0.7),
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}
