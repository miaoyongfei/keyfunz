import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../blocs/character/character_bloc.dart';
import '../blocs/character/character_state.dart';
import '../blocs/settings/settings_cubit.dart';

class HomeHubScreen extends StatefulWidget {
  const HomeHubScreen({super.key});

  @override
  State<HomeHubScreen> createState() => _HomeHubScreenState();
}

class _HomeHubScreenState extends State<HomeHubScreen> {
  late PageController _pageController;
  int _currentPage = 2; // Default to 拼音 (3rd item)

  static const List<_ModuleInfo> _modules = [
    _ModuleInfo(
      id: 'beginner',
      name: '入门',
      subtitle: '键盘基础练习',
      icon: Icons.keyboard,
      gradient: [AppColors.primary, AppColors.primaryLight],
    ),
    _ModuleInfo(
      id: 'english_words',
      name: '英语单词',
      subtitle: '小学到初中词汇',
      icon: Icons.abc,
      gradient: [Colors.blue, const Color(0xFF64B5F6)],
    ),
    _ModuleInfo(
      id: 'pinyin',
      name: '拼音',
      subtitle: '声母韵母练习',
      icon: Icons.translate,
      gradient: [Colors.orange, const Color(0xFFFFB74D)],
    ),
    _ModuleInfo(
      id: 'poetry',
      name: '古诗',
      subtitle: '经典古诗词',
      icon: Icons.auto_stories,
      gradient: [Colors.green, const Color(0xFF81C784)],
    ),
    _ModuleInfo(
      id: 'english_essays',
      name: '英语美文',
      subtitle: '英文短文阅读',
      icon: Icons.menu_book,
      gradient: [Colors.purple, const Color(0xFFBA68C8)],
    ),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController(
      viewportFraction: 0.65,
      initialPage: _currentPage,
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      body: SafeArea(
        child: BlocBuilder<CharacterBloc, CharacterState>(
          builder: (context, charState) {
            if (charState is! CharacterLoaded ||
                charState.selectedCharacter == null) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              );
            }

            final character = charState.selectedCharacter!;

            return Column(
              children: [
                // New user guide entry (non-blocking)
                if (character.hasSeenGuide == false || character.hasSeenGuide == 0)
                  GestureDetector(
                    onTap: () => context.go('/user-guide'),
                    child: Container(
                      margin: const EdgeInsets.only(top: AppSpacing.sm),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.sm,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.secondary.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppColors.secondary.withOpacity(0.5),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Icon(
                            Icons.new_releases,
                            color: AppColors.secondary,
                            size: 16,
                          ),
                          SizedBox(width: AppSpacing.xs),
                          Text(
                            '想快速了解功能？',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                            ),
                          ),
                          SizedBox(width: AppSpacing.xs),
                          Text(
                            '[开始引导]',
                            style: TextStyle(
                              color: AppColors.secondary,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                // Top bar with character info
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Row(
                    children: [
                      // Character avatar
                      GestureDetector(
                        onTap: () => context.go('/character-select'),
                        child: Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [AppColors.primary, AppColors.primaryLight],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(25),
                          ),
                          child: Center(
                            child: Text(
                              character.name.isNotEmpty
                                  ? character.name[0].toUpperCase()
                                  : '?',
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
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
                      ),
                      // Sound toggle
                      BlocBuilder<SettingsCubit, SettingsState>(
                        builder: (context, settingsState) {
                          return IconButton(
                            icon: Icon(
                              settingsState.soundEnabled
                                  ? Icons.volume_up
                                  : Icons.volume_off,
                              color: Colors.white,
                            ),
                            onPressed: () {
                              context.read<SettingsCubit>().toggleSound();
                            },
                          );
                        },
                      ),
                      // Settings
                      IconButton(
                        icon: const Icon(Icons.settings, color: Colors.white),
                        onPressed: () => context.go('/settings'),
                      ),
                      // More menu
                      PopupMenuButton<String>(
                        icon: const Icon(Icons.more_vert, color: Colors.white),
                        color: AppColors.surface,
                        onSelected: (value) {
                          switch (value) {
                            case 'theme':
                              context.go('/theme-switch');
                              break;
                            case 'stats':
                              context.go('/character-stats');
                              break;
                            case 'points':
                              context.go('/points');
                              break;
                            case 'badges':
                              context.go('/badges');
                              break;
                            case 'game':
                              context.go('/game');
                              break;
                          }
                        },
                        itemBuilder: (context) => [
                          const PopupMenuItem(
                            value: 'theme',
                            child: Row(
                              children: [
                                Icon(Icons.palette, color: Colors.purple, size: 20),
                                SizedBox(width: AppSpacing.sm),
                                Text('主题切换', style: TextStyle(color: Colors.white)),
                              ],
                            ),
                          ),
                          const PopupMenuItem(
                            value: 'stats',
                            child: Row(
                              children: [
                                Icon(Icons.emoji_events, color: Colors.amber, size: 20),
                                SizedBox(width: AppSpacing.sm),
                                Text('角色统计', style: TextStyle(color: Colors.white)),
                              ],
                            ),
                          ),
                          const PopupMenuItem(
                            value: 'points',
                            child: Row(
                              children: [
                                Icon(Icons.diamond, color: Colors.cyan, size: 20),
                                SizedBox(width: AppSpacing.sm),
                                Text('积分', style: TextStyle(color: Colors.white)),
                              ],
                            ),
                          ),
                          const PopupMenuItem(
                            value: 'badges',
                            child: Row(
                              children: [
                                Icon(Icons.military_tech, color: Colors.orange, size: 20),
                                SizedBox(width: AppSpacing.sm),
                                Text('徽章', style: TextStyle(color: Colors.white)),
                              ],
                            ),
                          ),
                          const PopupMenuItem(
                            value: 'game',
                            child: Row(
                              children: [
                                Icon(Icons.sports_esports, color: Colors.green, size: 20),
                                SizedBox(width: AppSpacing.sm),
                                Text('游戏中心', style: TextStyle(color: Colors.white)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                // Module carousel
                Expanded(
                  child: Column(
                    children: [
                      // Carousel cards
                      Expanded(
                        child: PageView.builder(
                          controller: _pageController,
                          itemCount: _modules.length,
                          onPageChanged: (index) {
                            setState(() {
                              _currentPage = index;
                            });
                          },
                          itemBuilder: (context, index) {
                            final module = _modules[index];
                            final isCurrentPage = index == _currentPage;

                            return AnimatedBuilder(
                              animation: _pageController,
                              builder: (context, child) {
                                double scale = 1.0;
                                if (_pageController.position.haveDimensions) {
                                  final diff = (_pageController.page ?? 0) - index;
                                  scale = (1 - diff.abs() * 0.2).clamp(0.8, 1.0);
                                }

                                return Transform.scale(
                                  scale: scale,
                                  child: child,
                                );
                              },
                              child: _ModuleCard(
                                module: module,
                                isSelected: isCurrentPage,
                                onTap: () => context.go('/level-list/${module.id}'),
                              ),
                            );
                          },
                        ),
                      ),
                      // Page indicator
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(_modules.length, (index) {
                            final isActive = index == _currentPage;
                            return GestureDetector(
                              onTap: () {
                                _pageController.animateToPage(
                                  index,
                                  duration: const Duration(milliseconds: 300),
                                  curve: Curves.easeInOut,
                                );
                              },
                              child: Container(
                                width: isActive ? 24 : 8,
                                height: 8,
                                margin: const EdgeInsets.symmetric(horizontal: 4),
                                decoration: BoxDecoration(
                                  color: isActive
                                      ? AppColors.primary
                                      : Colors.white.withOpacity(0.3),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            );
                          }),
                        ),
                      ),
                      // Module name tabs
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.md),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: _modules.asMap().entries.map((entry) {
                            final index = entry.key;
                            final module = entry.value;
                            final isActive = index == _currentPage;

                            return GestureDetector(
                              onTap: () {
                                _pageController.animateToPage(
                                  index,
                                  duration: const Duration(milliseconds: 300),
                                  curve: Curves.easeInOut,
                                );
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                                margin: const EdgeInsets.symmetric(horizontal: 4),
                                decoration: BoxDecoration(
                                  color: isActive
                                      ? module.gradient[0].withOpacity(0.3)
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: isActive
                                        ? module.gradient[0]
                                        : Colors.white.withOpacity(0.2),
                                  ),
                                ),
                                child: Text(
                                  module.name,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: isActive
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                    color: isActive
                                        ? Colors.white
                                        : Colors.white.withOpacity(0.6),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ),
                ),
                // Game entry
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: _GameEntry(
                    onTap: () => context.go('/game'),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ModuleInfo {
  final String id;
  final String name;
  final String subtitle;
  final IconData icon;
  final List<Color> gradient;

  const _ModuleInfo({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.icon,
    required this.gradient,
  });
}

class _ModuleCard extends StatelessWidget {
  final _ModuleInfo module;
  final bool isSelected;
  final VoidCallback onTap;

  const _ModuleCard({
    required this.module,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: module.gradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: module.gradient[0].withOpacity(0.4),
              blurRadius: isSelected ? 20 : 10,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Background icon
            Positioned(
              right: -16,
              bottom: -16,
              child: Icon(
                module.icon,
                size: 70,
                color: Colors.white.withOpacity(0.1),
              ),
            ),
            // Content
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    module.icon,
                    size: 28,
                    color: Colors.white,
                  ),
                  const Spacer(),
                  Text(
                    module.name,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    module.subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withOpacity(0.8),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Text(
                      '点击开始',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                      ),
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

class _GameEntry extends StatelessWidget {
  final VoidCallback onTap;

  const _GameEntry({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Colors.white.withOpacity(0.1),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Colors.pink, Color(0xFFFF8A80)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.sports_esports,
                color: Colors.white,
                size: 24,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '打字游戏',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    '青蛙过河 · 射击游戏',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withOpacity(0.6),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: Colors.white.withOpacity(0.4),
            ),
          ],
        ),
      ),
    );
  }
}
