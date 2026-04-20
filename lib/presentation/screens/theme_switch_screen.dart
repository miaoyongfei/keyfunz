import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../blocs/settings/settings_cubit.dart';

class ThemeSwitchScreen extends StatelessWidget {
  const ThemeSwitchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => context.go('/settings'),
        ),
        title: const Text(
          '主题切换',
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: BlocBuilder<SettingsCubit, SettingsState>(
        builder: (context, state) {
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              const Text(
                '选择你喜欢的主题',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.white70,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              ..._themes.map((theme) {
                final isSelected = state.themeId == theme['id'];
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: _ThemeCard(
                    themeId: theme['id'] as String,
                    name: theme['name'] as String,
                    description: theme['description'] as String,
                    colors: theme['colors'] as List<Color>,
                    isSelected: isSelected,
                    onTap: () {
                      context.read<SettingsCubit>().setTheme(theme['id'] as String);
                    },
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }
}

final List<Map<String, dynamic>> _themes = [
  {
    'id': 'default',
    'name': '趣味学习',
    'description': '明亮可爱卡通风格，适合儿童和初学者',
    'colors': [AppColors.primary, AppColors.primaryLight],
    'icon': Icons.school,
  },
  {
    'id': 'nba',
    'name': 'NBA篮球',
    'description': '红色金色，运动激情',
    'colors': [AppColors.nbaPrimary, AppColors.nbaSecondary],
    'icon': Icons.sports_basketball,
  },
  {
    'id': 'music_star',
    'name': '音乐明星',
    'description': '紫色霓虹，舞台灯光',
    'colors': [AppColors.musicStarPrimary, AppColors.musicStarSecondary],
    'icon': Icons.music_note,
  },
  {
    'id': 'movie_star',
    'name': '电影明星',
    'description': '好莱坞光影，经典黑白',
    'colors': [AppColors.movieStarPrimary, AppColors.movieStarSecondary],
    'icon': Icons.movie,
  },
  {
    'id': 'ancient_china',
    'name': '古风',
    'description': '水墨古风，山水诗词',
    'colors': [AppColors.ancientChinaPrimary, AppColors.ancientChinaSecondary],
    'icon': Icons.auto_awesome,
  },
  {
    'id': 'peppa_pig',
    'name': '小猪佩奇',
    'description': '粉色可爱，童趣盎然',
    'colors': [AppColors.peppaPigPrimary, AppColors.peppaPigSecondary],
    'icon': Icons.pets,
  },
];

class _ThemeCard extends StatefulWidget {
  final String themeId;
  final String name;
  final String description;
  final List<Color> colors;
  final bool isSelected;
  final VoidCallback onTap;

  const _ThemeCard({
    required this.themeId,
    required this.name,
    required this.description,
    required this.colors,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<_ThemeCard> createState() => _ThemeCardState();
}

class _ThemeCardState extends State<_ThemeCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.98).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _controller.forward(),
      onTapUp: (_) => _controller.reverse(),
      onTapCancel: () => _controller.reverse(),
      onTap: widget.onTap,
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: widget.colors,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: widget.isSelected ? Colors.white : Colors.transparent,
              width: widget.isSelected ? 3 : 0,
            ),
            boxShadow: [
              BoxShadow(
                color: widget.colors[0].withOpacity(0.3),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  widget.colors.isNotEmpty ? _themes.firstWhere((t) => t['id'] == widget.themeId)['icon'] as IconData : Icons.palette,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      widget.description,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.white.withOpacity(0.8),
                      ),
                    ),
                  ],
                ),
              ),
              if (widget.isSelected)
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.check,
                    color: AppColors.primary,
                    size: 20,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
