import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/di/injection.dart';
import '../../data/datasources/local_database.dart';
import '../blocs/character/character_bloc.dart';
import '../blocs/character/character_state.dart';

class NewUserGuideScreen extends StatefulWidget {
  const NewUserGuideScreen({super.key});

  @override
  State<NewUserGuideScreen> createState() => _NewUserGuideScreenState();
}

class _NewUserGuideScreenState extends State<NewUserGuideScreen>
    with SingleTickerProviderStateMixin {
  int _currentStep = 0;

  final List<_GuideStep> _steps = [
    _GuideStep(
      title: '创建角色',
      description: '这里是角色卡片，点击可以查看角色详情、切换角色或创建新角色。每个账号最多创建5个角色。',
      targetAnchor: Alignment.topLeft,
      guideAnchor: Alignment.bottomLeft,
      icon: Icons.person,
    ),
    _GuideStep(
      title: '练习模块',
      description: '这里展示了所有练习模块：入门、英语单词、拼音、古诗词、英语美文。选择你想练习的模块开始吧！',
      targetAnchor: Alignment.centerLeft,
      guideAnchor: Alignment.centerRight,
      icon: Icons.school,
    ),
    _GuideStep(
      title: '快捷入口',
      description: '这里有积分和徽章的快捷入口，查看你的积分余额和已解锁的徽章收集。',
      targetAnchor: Alignment.topRight,
      guideAnchor: Alignment.topLeft,
      icon: Icons.flash_on,
    ),
    _GuideStep(
      title: '开始练习',
      description: '引导完成！点击"开始练习"按钮进入入门模块，从基础键位开始你的打字之旅。',
      targetAnchor: Alignment.bottomCenter,
      guideAnchor: Alignment.topCenter,
      icon: Icons.celebration,
    ),
  ];

  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _markGuideCompleted() async {
    final charState = context.read<CharacterBloc>().state;
    if (charState is CharacterLoaded && charState.selectedCharacter != null) {
      final characterId = charState.selectedCharacter!.id!;
      final db = getIt<LocalDatabase>();
      await db.database.then((db) => db.update(
        'characters',
        {'has_seen_guide' : 1},
        where: 'id = ?',
        whereArgs: [characterId],
      ));
    }
  }

  void _nextStep() {
    if (_currentStep < _steps.length - 1) {
      setState(() {
        _currentStep++;
      });
    } else {
      _completeGuide();
    }
  }

  void _skipGuide() {
    _completeGuide();
  }

  void _completeGuide() {
    _markGuideCompleted();
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        context.go('/home');
      }
    });
  }

  void _startPracticing() {
    _markGuideCompleted();
    context.go('/typing/beginner');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          // Blur overlay
          GestureDetector(
            onTap: _skipGuide,
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
              child: Container(
                color: Colors.black.withOpacity(0.5),
              ),
            ),
          ),
          // Guide content
          SafeArea(
            child: Column(
              children: [
                // Top bar with skip button
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton.icon(
                        onPressed: _skipGuide,
                        icon: const Icon(Icons.close, color: Colors.white70, size: 18),
                        label: const Text(
                          '跳过',
                          style: TextStyle(color: Colors.white70),
                        ),
                      ),
                    ],
                  ),
                ),
                // Progress indicator
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
                  child: Row(
                    children: List.generate(_steps.length, (index) {
                      return Expanded(
                        child: Container(
                          height: 4,
                          margin: const EdgeInsets.symmetric(horizontal: 2),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(2),
                            color: index <= _currentStep
                                ? AppColors.primary
                                : Colors.white.withOpacity(0.3),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
                const Spacer(),
                // Guide card
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: AnimatedBuilder(
                    animation: _pulseAnimation,
                    builder: (context, child) {
                      return Container(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: AppColors.primary
                                .withOpacity(0.3 + _pulseAnimation.value * 0.3),
                            width: 2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary
                                  .withOpacity(0.2 * _pulseAnimation.value),
                              blurRadius: 20,
                              spreadRadius: 5,
                            ),
                          ],
                        ),
                        child: child,
                      );
                    },
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [AppColors.primary, AppColors.primaryLight],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(32),
                          ),
                          child: Icon(
                            _steps[_currentStep].icon,
                            color: Colors.white,
                            size: 32,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          '步骤 ${_currentStep + 1}/${_steps.length}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.white.withOpacity(0.6),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          _steps[_currentStep].title,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          _steps[_currentStep].description,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white.withOpacity(0.8),
                            height: 1.5,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Row(
                          children: [
                            if (_currentStep > 0)
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () {
                                    setState(() {
                                      _currentStep--;
                                    });
                                  },
                                  style: OutlinedButton.styleFrom(
                                    side: const BorderSide(color: Colors.white54),
                                    padding: const EdgeInsets.symmetric(vertical: 12),
                                  ),
                                  child: const Text(
                                    '上一步',
                                    style: TextStyle(color: Colors.white70),
                                  ),
                                ),
                              ),
                            if (_currentStep > 0) const SizedBox(width: AppSpacing.md),
                            Expanded(
                              flex: _currentStep == 0 ? 1 : 1,
                              child: ElevatedButton(
                                onPressed: _nextStep,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                ),
                                child: Text(
                                  _currentStep == _steps.length - 1
                                      ? '完成引导'
                                      : '下一步',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (_currentStep == _steps.length - 1) ...[
                          const SizedBox(height: AppSpacing.sm),
                          TextButton(
                            onPressed: _startPracticing,
                            child: const Text(
                              '开始练习 →',
                              style: TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GuideStep {
  final String title;
  final String description;
  final Alignment targetAnchor;
  final Alignment guideAnchor;
  final IconData icon;

  const _GuideStep({
    required this.title,
    required this.description,
    required this.targetAnchor,
    required this.guideAnchor,
    required this.icon,
  });
}
