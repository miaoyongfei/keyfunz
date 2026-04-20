import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../presentation/screens/splash_screen.dart';
import '../../presentation/screens/login_screen.dart';
import '../../presentation/screens/register_screen.dart';
import '../../presentation/screens/character_select_screen.dart';
import '../../presentation/screens/character_create_screen.dart';
import '../../presentation/screens/home_hub_screen.dart';
import '../../presentation/screens/level_list_screen.dart';
import '../../presentation/screens/typing_screen.dart';
import '../../presentation/screens/game_screen.dart';
import '../../presentation/screens/settings_screen.dart';
import '../../presentation/screens/theme_switch_screen.dart';
import '../../presentation/screens/character_stats_screen.dart';
import '../../presentation/screens/points_screen.dart';
import '../../presentation/screens/badge_screen.dart';
import '../../presentation/screens/help_center_screen.dart';
import '../../presentation/screens/new_user_guide_screen.dart';
import '../../presentation/screens/level_complete_screen.dart';
import '../../presentation/screens/game_fail_screen.dart';

class AppRouter {
  AppRouter._();

  static final GoRouter router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/character-select',
        builder: (context, state) => const CharacterSelectScreen(),
      ),
      GoRoute(
        path: '/character-create',
        builder: (context, state) => const CharacterCreateScreen(),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const HomeHubScreen(),
      ),
      GoRoute(
        path: '/level-list/:moduleType',
        builder: (context, state) {
          final moduleType = state.pathParameters['moduleType'] ?? 'beginner';
          return LevelListScreen(moduleType: moduleType);
        },
      ),
      GoRoute(
        path: '/typing/:moduleType',
        builder: (context, state) {
          final moduleType = state.pathParameters['moduleType'] ?? 'beginner';
          final level = int.tryParse(state.uri.queryParameters['level'] ?? '') ?? 1;
          return TypingScreen(moduleType: moduleType, level: level);
        },
      ),
      GoRoute(
        path: '/game',
        builder: (context, state) => const GameScreen(),
      ),
      GoRoute(
        path: '/game/play',
        builder: (context, state) => const GamePlayScreen(),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: '/theme-switch',
        builder: (context, state) => const ThemeSwitchScreen(),
      ),
      GoRoute(
        path: '/character-stats',
        builder: (context, state) => const CharacterStatsScreen(),
      ),
      GoRoute(
        path: '/points',
        builder: (context, state) => const PointsScreen(),
      ),
      GoRoute(
        path: '/badges',
        builder: (context, state) => const BadgeScreen(),
      ),
      GoRoute(
        path: '/help-center',
        builder: (context, state) => const HelpCenterScreen(),
      ),
      GoRoute(
        path: '/user-guide',
        builder: (context, state) => const NewUserGuideScreen(),
      ),
      GoRoute(
        path: '/level-complete',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return LevelCompleteScreen(
            moduleType: extra?['moduleType'] ?? 'beginner',
            level: extra?['level'] ?? 1,
            totalKeys: extra?['totalKeys'] ?? 0,
            correctKeys: extra?['correctKeys'] ?? 0,
            wrongKeys: extra?['wrongKeys'] ?? 0,
            charCount: extra?['charCount'] ?? 0,
            timeMs: extra?['timeMs'] ?? 0,
            maxCombo: extra?['maxCombo'] ?? 0,
            score: extra?['score'] ?? 0,
            bestScore: extra?['bestScore'],
            bestWpm: extra?['bestWpm'],
            bestAccuracy: extra?['bestAccuracy'],
            passed: extra?['passed'] ?? false,
            failCount: extra?['failCount'] ?? 0,
            earnedPoints: extra?['earnedPoints'] ?? 0,
          );
        },
      ),
      GoRoute(
        path: '/game-fail',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return GameFailScreen(
            moduleType: extra?['moduleType'] ?? '',
            score: extra?['score'] ?? 0,
            maxCombo: extra?['maxCombo'] ?? 0,
            survivalTimeMs: extra?['survivalTimeMs'] ?? 0,
            difficulty: extra?['difficulty'] ?? 'easy',
          );
        },
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text('Page not found: ${state.uri.path}'),
      ),
    ),
  );
}
