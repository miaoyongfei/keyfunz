import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../blocs/auth/auth_bloc.dart';
import '../blocs/auth/auth_event.dart';
import '../blocs/settings/settings_cubit.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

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
          '设置',
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: BlocBuilder<SettingsCubit, SettingsState>(
        builder: (context, state) {
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              _SectionHeader(title: '音效设置'),
              const SizedBox(height: AppSpacing.sm),
              _SettingsTile(
                title: '音效',
                subtitle: state.soundEnabled ? '已开启' : '已关闭',
                leading: Icon(
                  state.soundEnabled ? Icons.volume_up : Icons.volume_off,
                  color: AppColors.primary,
                ),
                trailing: Switch(
                  value: state.soundEnabled,
                  onChanged: (_) {
                    context.read<SettingsCubit>().toggleSound();
                  },
                  activeColor: AppColors.primary,
                ),
              ),
              if (state.soundEnabled) ...[
                const SizedBox(height: AppSpacing.md),
                _SettingsTile(
                  title: '音量',
                  subtitle: '${state.soundVolume * 10}%',
                  leading: const Icon(
                    Icons.volume_down,
                    color: AppColors.primary,
                  ),
                  trailing: SizedBox(
                    width: 150,
                    child: Slider(
                      value: state.soundVolume.toDouble(),
                      min: 0,
                      max: 10,
                      divisions: 10,
                      activeColor: AppColors.primary,
                      inactiveColor: Colors.white.withOpacity(0.3),
                      onChanged: (value) {
                        context.read<SettingsCubit>().setSoundVolume(value.round());
                      },
                    ),
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.xl),
              _SectionHeader(title: '主题设置'),
              const SizedBox(height: AppSpacing.sm),
              _SettingsTile(
                title: '主题切换',
                subtitle: _getThemeName(state.themeId),
                leading: const Icon(
                  Icons.palette,
                  color: AppColors.primary,
                ),
                trailing: const Icon(
                  Icons.chevron_right,
                  color: Colors.white54,
                ),
                onTap: () => context.go('/theme-switch'),
              ),
              const SizedBox(height: AppSpacing.xl),
              _SectionHeader(title: '账户'),
              const SizedBox(height: AppSpacing.sm),
              _SettingsTile(
                title: '退出登录',
                subtitle: '切换账户',
                leading: const Icon(
                  Icons.logout,
                  color: AppColors.error,
                ),
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      backgroundColor: AppColors.surface,
                      title: const Text(
                        '退出登录',
                        style: TextStyle(color: Colors.white),
                      ),
                      content: const Text(
                        '确定要退出当前账户吗？',
                        style: TextStyle(color: Colors.white70),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: const Text('取消'),
                        ),
                        ElevatedButton(
                          onPressed: () {
                            Navigator.pop(ctx);
                            context.read<AuthBloc>().add(const AuthLogoutRequested());
                            context.go('/login');
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.error,
                          ),
                          child: const Text('确定'),
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: AppSpacing.xl),
              _SectionHeader(title: '关于'),
              const SizedBox(height: AppSpacing.sm),
              _SettingsTile(
                title: '帮助中心',
                subtitle: '常见问题解答',
                leading: const Icon(
                  Icons.help_outline,
                  color: AppColors.primary,
                ),
                trailing: const Icon(
                  Icons.chevron_right,
                  color: Colors.white54,
                ),
                onTap: () => context.go('/help-center'),
              ),
              _SettingsTile(
                title: '新手引导',
                subtitle: '快速了解功能',
                leading: const Icon(
                  Icons.menu_book,
                  color: AppColors.primary,
                ),
                trailing: const Icon(
                  Icons.chevron_right,
                  color: Colors.white54,
                ),
                onTap: () => context.go('/user-guide'),
              ),
              _SettingsTile(
                title: '版本',
                subtitle: '1.0.0',
                leading: const Icon(
                  Icons.info_outline,
                  color: AppColors.primary,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

String _getThemeName(String themeId) {
  switch (themeId) {
    case 'default':
      return '趣味学习';
    case 'nba':
      return 'NBA篮球';
    case 'music_star':
      return '音乐明星';
    case 'movie_star':
      return '电影明星';
    case 'ancient_china':
      return '古风';
    case 'peppa_pig':
      return '小猪佩奇';
    default:
      return '趣味学习';
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: Colors.white.withOpacity(0.7),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _SettingsTile({
    required this.title,
    required this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            if (leading != null) ...[
              leading!,
              const SizedBox(width: AppSpacing.md),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withOpacity(0.7),
                    ),
                  ),
                ],
              ),
            ),
            if (trailing != null) trailing!,
          ],
        ),
      ),
    );
  }
}
