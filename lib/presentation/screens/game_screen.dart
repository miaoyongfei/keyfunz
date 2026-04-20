import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../blocs/character/character_bloc.dart';
import '../blocs/character/character_state.dart';
import '../blocs/game/game_bloc.dart';
import '../blocs/game/game_event.dart';
import '../blocs/game/game_state.dart';
import '../widgets/frog_game_widget.dart';
import '../widgets/shooting_game_widget.dart';

class GameScreen extends StatelessWidget {
  const GameScreen({super.key});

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
          '游戏',
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          children: [
            // Game type selection
            const Text(
              '选择游戏模式',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Row(
              children: [
                Expanded(
                  child: _GameTypeCard(
                    title: '青蛙过河',
                    icon: Icons.water,
                    description: '输入正确单词青蛙前进',
                    gradient: [Colors.green, Colors.green.shade300],
                    onTap: () => _showDifficultyDialog(
                      context,
                      GameType.frogCrossing,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: _GameTypeCard(
                    title: '射击游戏',
                    icon: Icons.sports_esports,
                    description: '输入正确单词进行射击',
                    gradient: [Colors.red, Colors.red.shade300],
                    onTap: () => _showDifficultyDialog(
                      context,
                      GameType.shooting,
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

  void _showDifficultyDialog(BuildContext context, GameType gameType) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text(
          '选择难度',
          style: TextStyle(color: Colors.white),
          textAlign: TextAlign.center,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _DifficultyButton(
              label: '简单',
              subtitle: '每个单词10秒',
              color: Colors.green,
              onTap: () {
                Navigator.pop(ctx);
                _startGame(context, gameType, GameDifficulty.easy);
              },
            ),
            const SizedBox(height: AppSpacing.sm),
            _DifficultyButton(
              label: '困难',
              subtitle: '每个单词7秒',
              color: Colors.orange,
              onTap: () {
                Navigator.pop(ctx);
                _startGame(context, gameType, GameDifficulty.hard);
              },
            ),
            const SizedBox(height: AppSpacing.sm),
            _DifficultyButton(
              label: '地狱',
              subtitle: '每个单词3秒',
              color: Colors.red,
              onTap: () {
                Navigator.pop(ctx);
                _startGame(context, gameType, GameDifficulty.hell);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _startGame(
    BuildContext context,
    GameType gameType,
    GameDifficulty difficulty,
  ) {
    final charState = context.read<CharacterBloc>().state;
    if (charState is CharacterLoaded &&
        charState.selectedCharacter != null) {
      context.read<GameBloc>().add(GameStarted(
            characterId: charState.selectedCharacter!.id!,
            gameType: gameType,
            difficulty: difficulty,
          ));
      context.go('/game/play');
    }
  }
}

class _GameTypeCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final String description;
  final List<Color> gradient;
  final VoidCallback onTap;

  const _GameTypeCard({
    required this.title,
    required this.icon,
    required this.description,
    required this.gradient,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 200,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: gradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: gradient[0].withOpacity(0.3),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 48,
              color: Colors.white,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Text(
                description,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.white.withOpacity(0.8),
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DifficultyButton extends StatelessWidget {
  final String label;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _DifficultyButton({
    required this.label,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: color.withOpacity(0.2),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.play_arrow,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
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
          ],
        ),
      ),
    );
  }
}

// Game Play Screen
class GamePlayScreen extends StatefulWidget {
  const GamePlayScreen({super.key});

  @override
  State<GamePlayScreen> createState() => _GamePlayScreenState();
}

class _GamePlayScreenState extends State<GamePlayScreen> {
  final _inputController = TextEditingController();
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _inputController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<GameBloc, GameState>(
      listener: (context, state) {
        if (state.status == GameStatus.completed) {
          _showGameOverDialog(context, state, true);
        } else if (state.status == GameStatus.gameOver) {
          _showGameOverDialog(context, state, false);
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.backgroundDark,
          body: SafeArea(
            child: Column(
              children: [
                // Top HUD
                _GameHUD(
                  health: state.health,
                  score: state.score,
                  timeRemaining: state.timeRemaining,
                  maxHealth: state.maxHealth,
                ),
                // Game visualization area
                Expanded(
                  flex: 2,
                  child: state.gameType == GameType.frogCrossing
                      ? FrogGameWidget(
                          wordIndex: state.wordIndex,
                          totalWords: state.words.length,
                          animationTrigger: state.animationTrigger,
                          isCorrect: true,
                        )
                      : ShootingGameWidget(
                          wordIndex: state.wordIndex,
                          totalWords: state.words.length,
                          animationTrigger: state.animationTrigger,
                          isCorrect: true,
                        ),
                ),
                // Word display and input
                Expanded(
                  flex: 1,
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Current word
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(AppSpacing.xl),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            state.currentWord,
                            style: const TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              fontFamily: 'monospace',
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        // Input field
                        TextField(
                          controller: _inputController,
                          focusNode: _focusNode,
                          autofocus: true,
                          style: const TextStyle(
                            fontSize: 24,
                            color: Colors.white,
                          ),
                          decoration: InputDecoration(
                            hintText: '输入单词...',
                            hintStyle: TextStyle(
                              color: Colors.white.withOpacity(0.3),
                            ),
                            filled: true,
                            fillColor: Colors.white.withOpacity(0.1),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                          ),
                          onSubmitted: (value) {
                            context
                                .read<GameBloc>()
                                .add(GameWordSubmitted(value));
                            _inputController.clear();
                            _focusNode.requestFocus();
                          },
                        ),
                        const SizedBox(height: AppSpacing.md),
                        // Submit button
                        ElevatedButton(
                          onPressed: () {
                            context
                                .read<GameBloc>()
                                .add(GameWordSubmitted(_inputController.text));
                            _inputController.clear();
                            _focusNode.requestFocus();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.xxl,
                              vertical: AppSpacing.md,
                            ),
                          ),
                          child: const Text('确认'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showGameOverDialog(
    BuildContext context,
    GameState state,
    bool isWin,
  ) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(
          isWin ? '恭喜通关！' : '游戏结束',
          style: const TextStyle(color: Colors.white),
          textAlign: TextAlign.center,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isWin ? Icons.emoji_events : Icons.sentiment_dissatisfied,
              size: 64,
              color: isWin ? Colors.amber : Colors.grey,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              '得分: ${state.finalScore ?? 0}',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
        actions: [
          OutlinedButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.go('/game');
            },
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
            ),
            child: const Text('返回'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              // Restart with same settings
              final gameBloc = context.read<GameBloc>();
              final currentState = gameBloc.state;
              if (currentState.characterId != null &&
                  currentState.gameType != null &&
                  currentState.difficulty != null) {
                gameBloc.add(GameStarted(
                  characterId: currentState.characterId!,
                  gameType: currentState.gameType!,
                  difficulty: currentState.difficulty!,
                ));
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
            ),
            child: const Text('再来一局'),
          ),
        ],
      ),
    );
  }
}

class _GameHUD extends StatelessWidget {
  final int health;
  final int score;
  final int timeRemaining;
  final int maxHealth;

  const _GameHUD({
    required this.health,
    required this.score,
    required this.timeRemaining,
    required this.maxHealth,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      color: Colors.black.withOpacity(0.3),
      child: Row(
        children: [
          // Health bar
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '生命值',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white.withOpacity(0.7),
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                LinearProgressIndicator(
                  value: health / maxHealth,
                  backgroundColor: Colors.white.withOpacity(0.2),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    health > 50 ? Colors.green : Colors.red,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          // Time
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: timeRemaining <= 3 ? Colors.red : AppColors.primary,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '${timeRemaining}s',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          // Score
          Expanded(
            flex: 1,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '得分',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white.withOpacity(0.7),
                  ),
                ),
                Text(
                  '$score',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.amber,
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
