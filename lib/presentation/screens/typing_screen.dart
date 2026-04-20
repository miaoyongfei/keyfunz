import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../blocs/character/character_bloc.dart';
import '../blocs/character/character_state.dart';
import '../blocs/typing/typing_bloc.dart';
import '../blocs/typing/typing_event.dart';
import '../blocs/typing/typing_state.dart';

class TypingScreen extends StatefulWidget {
  final String moduleType;
  final int level;

  const TypingScreen({
    super.key,
    required this.moduleType,
    this.level = 1,
  });

  @override
  State<TypingScreen> createState() => _TypingScreenState();
}

class _TypingScreenState extends State<TypingScreen> {
  final _inputController = TextEditingController();
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _startSession();
  }

  void _startSession() {
    final charState = context.read<CharacterBloc>().state;
    if (charState is CharacterLoaded && charState.selectedCharacter != null) {
      context.read<TypingBloc>().add(TypingSessionStarted(
            characterId: charState.selectedCharacter!.id!,
            moduleType: widget.moduleType,
            level: widget.level,
          ));
    }
  }

  @override
  void dispose() {
    _inputController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<TypingBloc, TypingSessionState>(
      listener: (context, state) {
        if (state.status == TypingSessionStatus.completed) {
          context.go('/level-complete', extra: {
            'moduleType': widget.moduleType,
            'level': state.level ?? 1,
            'totalKeys': state.correctChars + state.incorrectChars,
            'correctKeys': state.correctChars,
            'wrongKeys': state.incorrectChars,
            'charCount': state.totalChars,
            'timeMs': state.elapsedMs,
            'maxCombo': state.correctChars,
            'score': state.score ?? 0,
            'bestScore': null,
            'bestWpm': null,
            'bestAccuracy': null,
            'passed': (state.score ?? 0) >= 80,
            'failCount': 0,
            'earnedPoints': state.earnedPoints ?? 0,
          });
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.backgroundDark,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.close, color: Colors.white),
              onPressed: () {
                context.read<TypingBloc>().add(const TypingSessionCancelled());
                context.go('/home');
              },
            ),
            title: Text(
              widget.moduleType == 'beginner'
                  ? _getBeginnerLevelName(state.level ?? 1)
                  : _getModuleName(widget.moduleType),
              style: const TextStyle(color: Colors.white, fontSize: 16),
            ),
            actions: [
              if (state.status == TypingSessionStatus.inProgress)
                IconButton(
                  icon: const Icon(Icons.pause, color: Colors.white),
                  onPressed: () {
                    context.read<TypingBloc>().add(const TypingSessionPaused());
                  },
                ),
            ],
          ),
          body: _buildBody(context, state),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, TypingSessionState state) {
    switch (state.status) {
      case TypingSessionStatus.initial:
      case TypingSessionStatus.loading:
        return const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        );
      case TypingSessionStatus.paused:
        return _buildPausedView(context);
      case TypingSessionStatus.inProgress:
        return _buildTypingView(context, state);
      case TypingSessionStatus.completed:
      case TypingSessionStatus.error:
        return const SizedBox.shrink();
    }
  }

  Widget _buildPausedView(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.pause_circle_outline,
            size: 80,
            color: AppColors.primary,
          ),
          const SizedBox(height: AppSpacing.lg),
          const Text(
            '已暂停',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          ElevatedButton(
            onPressed: () {
              context.read<TypingBloc>().add(const TypingSessionResumed());
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.xl,
                vertical: AppSpacing.md,
              ),
            ),
            child: const Text('继续'),
          ),
        ],
      ),
    );
  }

  Widget _buildTypingView(BuildContext context, TypingSessionState state) {
    return Column(
      children: [
        // Progress bar
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '进度: ${state.correctChars}/${state.totalChars}',
                    style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 13),
                  ),
                  Text(
                    '用时: ${_formatTime(state.elapsedMs)}',
                    style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 13),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              LinearProgressIndicator(
                value: state.totalChars > 0
                    ? (state.correctChars + state.incorrectChars) / state.totalChars
                    : 0,
                backgroundColor: Colors.white.withOpacity(0.2),
                valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
              ),
            ],
          ),
        ),

        // Target text display (takes most space — this is what user watches)
        Expanded(
          flex: widget.moduleType == 'beginner' ? 4 : 5,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  // Level hint for beginner
                  if (widget.moduleType == 'beginner' && state.targetKeys.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _KeyBadge(
                            keyChar: state.targetKeys[0],
                            hand: _getHand(state.targetKeys[0]),
                            isHighlight: true,
                          ),
                          const SizedBox(width: 12),
                          Text(
                            '双 手',
                            style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12),
                          ),
                          const SizedBox(width: 12),
                          _KeyBadge(
                            keyChar: state.targetKeys.length > 1 ? state.targetKeys[1] : state.targetKeys[0],
                            hand: _getHand(state.targetKeys.length > 1 ? state.targetKeys[1] : state.targetKeys[0]),
                            isHighlight: true,
                          ),
                        ],
                      ),
                    ),
                  Expanded(
                    child: SingleChildScrollView(
                      child: _buildTargetText(state),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        // Input field
        Expanded(
          flex: 1,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: TextField(
              controller: _inputController,
              focusNode: _focusNode,
              autofocus: true,
              style: TextStyle(
                fontSize: 13,
                color: Colors.white,
                fontFamily: 'monospace',
                letterSpacing: 0,
              ),
              decoration: InputDecoration(
                hintText: '开始输入...',
                hintStyle: TextStyle(color: Colors.white.withOpacity(0.3)),
                filled: true,
                fillColor: Colors.white.withOpacity(0.1),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (value) {
                context.read<TypingBloc>().add(TypingInputChanged(value));
              },
            ),
          ),
        ),

        // Keyboard visual guide for beginner module
        if (widget.moduleType == 'beginner' && state.targetKeys.isNotEmpty)
          _KeyboardGuide(targetKeys: state.targetKeys, currentChar: _getCurrentChar(state)),
      ],
    );
  }

  Widget _buildTargetText(TypingSessionState state) {
    final input = state.currentInput;

    // Poetry mode: display Chinese characters with per-char color feedback.
    if (state.isChineseMode && state.chineseText.isNotEmpty) {
      return _buildChineseDisplay(state.chineseText, input, state.pinyinCharIndices);
    }

    // Essay mode: render word chips using essayWordChips boundaries.
    if (state.essayWordChips.isNotEmpty) {
      return _buildEssayChips(state.essayWordChips, input);
    }

    // Default: word-level Wrap with per-char color (english_words, pinyin, beginner).
    final tokens = state.targetText.split(' ');
    if (tokens.length == 1 && tokens[0].isEmpty) {
      return _buildCharGrid(state.targetText, input, charSpacing: 120, fontSize: 80);
    }
    return Wrap(spacing: 12, runSpacing: 12, children: _buildWordChips(tokens, input));
  }

  /// Renders Chinese characters with per-char color based on pinyin typing progress.
  /// Uses pinyinCharIndices to map typed character position → which Chinese chars to color.
  Widget _buildChineseDisplay(String chineseText, String input, List<int> pinyinCharIndices) {
    // typedCount = how many characters of the pinyin (no-space) string have been typed
    final typedCount = input.length;
    return Wrap(
      spacing: 20,
      runSpacing: 16,
      children: List.generate(chineseText.length, (index) {
        final char = chineseText[index];
        // Find how many Chinese chars are "confirmed" (their pinyin syllables are fully typed)
        int charsTyped = 0;
        for (int i = 0; i < pinyinCharIndices.length && i < chineseText.length; i++) {
          final pinyinStart = pinyinCharIndices[i];
          if (typedCount > pinyinStart) {
            charsTyped = i + 1;
          }
        }
        final isTyped = index < charsTyped;
        final isCorrect = isTyped;
        Color color;
        if (!isTyped) {
          color = Colors.white.withOpacity(0.35);
        } else if (isCorrect) {
          color = AppColors.success;
        } else {
          color = AppColors.error;
        }
        return SizedBox(
          width: 52,
          child: Text(
            char,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 48,
              fontFamily: 'monospace',
              height: 1.2,
              color: color,
              fontWeight: isTyped ? FontWeight.bold : FontWeight.normal,
              decoration: isTyped && !isCorrect ? TextDecoration.underline : null,
              decorationColor: AppColors.error,
            ),
          ),
        );
      }),
    );
  }

  /// Renders essay words as chips with visual spacing (no actual space chars in targetText).
  /// essayWordChips provides {word, startOffset, endOffset} for each word.
  /// SpaceSizedBox adds visual gap without being an interactive widget.
  Widget _buildEssayChips(List<Map<String, dynamic>> chips, String input) {
    return Wrap(
      spacing: 0,
      runSpacing: 12,
      children: _buildEssayChipList(chips, input),
    );
  }

  List<Widget> _buildEssayChipList(List<Map<String, dynamic>> chips, String input) {
    final widgets = <Widget>[];
    for (int i = 0; i < chips.length; i++) {
      final chip = chips[i];
      final word = chip['word'] as String;
      final start = chip['startOffset'] as int;

      widgets.add(_EssayChip(word: word, startOffset: start, typed: input));

      // Add visual spacing after each word (except last)
      if (i < chips.length - 1) {
        widgets.add(const SpaceSizedBox(width: 18));
      }
    }
    return widgets;
  }

  /// Builds word chips with correct global character offsets.
  /// Each token (word) knows its start position in the full target string.
  List<Widget> _buildWordChips(List<String> tokens, String input) {
    final chips = <Widget>[];
    int globalOffset = 0;

    for (final word in tokens) {
      if (word.isEmpty) {
        globalOffset++; // skip the space char
        continue;
      }
      chips.add(_WordChip(
        word: word,
        globalOffset: globalOffset,
        typed: input,
      ));
      globalOffset += word.length; // word chars
      globalOffset++; // the space after (will be offset for next word)
    }
    return chips;
  }

  /// For modules without word boundaries (beginner): character grid with fixed spacing
  Widget _buildCharGrid(String target, String input, {required double charSpacing, required double fontSize}) {
    final boxWidth = fontSize + 32; // generous padding around each letter
    return Wrap(
      spacing: charSpacing,
      runSpacing: 16,
      children: List.generate(target.length, (index) {
        final char = target[index];
        final isTyped = index < input.length;
        final isCorrect = isTyped && input[index] == target[index];
        return SizedBox(
          width: boxWidth,
          child: Text(
            char,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: fontSize,
              fontFamily: 'monospace',
              height: 1.2,
              color: isTyped
                  ? (isCorrect ? AppColors.success : AppColors.error)
                  : Colors.white.withOpacity(0.5),
              fontWeight: isTyped ? FontWeight.bold : FontWeight.normal,
              decoration: isTyped && !isCorrect ? TextDecoration.underline : null,
              decorationColor: AppColors.error,
            ),
          ),
        );
      }),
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
      default:
        return '练习';
    }
  }

  static const _beginnerLevelNames = [
    '第1关 · 左手食指键位',
    '第2关 · 左手中指键位',
    '第3关 · 左手无名指键位',
    '第4关 · 左手小指键位',
    '第5关 · 左手食指上排',
    '第6关 · 左手食指上排进阶',
    '第7关 · 上排元音键',
    '第8关 · 上排元音键进阶',
    '第9关 · 上排外侧键',
    '第10关 · 上排角落键',
    '第11关 · 下排食指键',
    '第12关 · 下排配合键',
  ];

  String _getBeginnerLevelName(int level) {
    final index = (level - 1).clamp(0, _beginnerLevelNames.length - 1);
    return _beginnerLevelNames[index];
  }

  String _formatTime(int ms) {
    final seconds = (ms / 1000).floor();
    final minutes = (seconds / 60).floor();
    final remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  String? _getCurrentChar(TypingSessionState state) {
    if (state.currentInput.length < state.targetText.length) {
      return state.targetText[state.currentInput.length].toUpperCase();
    }
    return null;
  }

  String _getHand(String key) {
    const leftHand = {'A', 'S', 'D', 'F', 'Q', 'W', 'E', 'R', 'T', 'G', 'Z', 'X', 'C', 'V'};
    return leftHand.contains(key.toUpperCase()) ? '左手' : '右手';
  }
}

/// Invisible widget that takes up space but is not interactive.
class SpaceSizedBox extends StatelessWidget {
  final double width;
  const SpaceSizedBox({super.key, required this.width});
  @override
  Widget build(BuildContext context) => SizedBox(width: width);
}

/// Renders a single essay word with per-char color based on typing progress.
/// Each word's start offset in the joined (no-space) target string is provided,
/// so we can compare typed characters against the word's characters accurately.
class _EssayChip extends StatelessWidget {
  final String word;
  final int startOffset;
  final String typed; // full typed input (no spaces)

  const _EssayChip({
    required this.word,
    required this.startOffset,
    required this.typed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.06),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Colors.white.withOpacity(0.12)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(
            fontSize: 30,
            fontFamily: 'monospace',
            fontWeight: FontWeight.w500,
            letterSpacing: 0.5,
          ),
          children: List.generate(word.length, (i) {
            return TextSpan(
              text: word[i],
              style: TextStyle(color: _charColor(i)),
            );
          }),
        ),
      ),
    );
  }

  Color _charColor(int charIndex) {
    final globalIndex = startOffset + charIndex;
    if (globalIndex >= typed.length) {
      return Colors.white.withOpacity(0.4);
    }
    final typedChar = typed[globalIndex];
    final targetChar = word[charIndex];
    return typedChar == targetChar ? AppColors.success : AppColors.error;
  }
}

/// Renders a word with per-character color based on typing progress.
/// Each word is a chip-style container; spaces between chips are handled by Wrap.
class _WordChip extends StatelessWidget {
  final String word;
  final int globalOffset; // char offset of this word in the full target string
  final String typed; // full input string from state

  const _WordChip({
    required this.word,
    required this.globalOffset,
    required this.typed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.06),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Colors.white.withOpacity(0.12)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(
            fontSize: 30,
            fontFamily: 'monospace',
            fontWeight: FontWeight.w500,
            letterSpacing: 0.5,
          ),
          children: List.generate(word.length, (i) {
            return TextSpan(
              text: word[i],
              style: TextStyle(color: _charColor(i)),
            );
          }),
        ),
      ),
    );
  }

  Color _charColor(int charIndex) {
    final globalIndex = globalOffset + charIndex;
    if (globalIndex >= typed.length) {
      return Colors.white.withOpacity(0.4); // not yet typed
    }
    final typedChar = typed[globalIndex];
    final targetChar = word[charIndex];
    if (typedChar == targetChar) {
      return AppColors.success; // correct
    } else {
      return AppColors.error; // incorrect
    }
  }
}

class _KeyBadge extends StatelessWidget {
  final String keyChar;
  final String hand;
  final bool isHighlight;

  const _KeyBadge({
    required this.keyChar,
    required this.hand,
    this.isHighlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: isHighlight ? AppColors.primary.withOpacity(0.3) : Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: isHighlight ? AppColors.primary : Colors.white.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            keyChar.toUpperCase(),
            style: TextStyle(
              color: isHighlight ? Colors.white : Colors.white.withOpacity(0.6),
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            hand,
            style: TextStyle(
              color: isHighlight ? Colors.white.withOpacity(0.8) : Colors.white.withOpacity(0.4),
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}

class _KeyboardGuide extends StatelessWidget {
  final List<String> targetKeys;
  final String? currentChar;

  const _KeyboardGuide({required this.targetKeys, this.currentChar});

  @override
  Widget build(BuildContext context) {
    final upper = targetKeys.map((k) => k.toUpperCase()).toSet().toList();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        border: Border(top: BorderSide(color: Colors.white.withOpacity(0.1))),
      ),
      child: Column(
        children: [
          // Current key hint
          if (currentChar != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '下一个: ',
                    style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      currentChar!,
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _getHandLabel(currentChar!),
                    style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12),
                  ),
                ],
              ),
            ),
          // ASDF row
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: 'QWERTYASDFGHJKL'.split('').map((key) {
              final isTarget = upper.contains(key);
              return _KeyCap(keyLabel: key, isTarget: isTarget);
            }).toList(),
          ),
          const SizedBox(height: 4),
          // ZXCV row
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: 'ZXCVBNM'.split('').map((key) {
              final isTarget = upper.contains(key);
              return _KeyCap(keyLabel: key, isTarget: isTarget);
            }).toList(),
          ),
        ],
      ),
    );
  }

  String _getHandLabel(String key) {
    const leftHand = {'A', 'S', 'D', 'F', 'Q', 'W', 'E', 'R', 'T', 'G', 'Z', 'X', 'C', 'V'};
    return leftHand.contains(key.toUpperCase()) ? '左手' : '右手';
  }
}

class _KeyCap extends StatelessWidget {
  final String keyLabel;
  final bool isTarget;

  const _KeyCap({required this.keyLabel, this.isTarget = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 28,
      height: 28,
      margin: const EdgeInsets.symmetric(horizontal: 2),
      decoration: BoxDecoration(
        color: isTarget ? AppColors.primary.withOpacity(0.8) : Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(5),
        border: Border.all(
          color: isTarget ? AppColors.primary : Colors.white.withOpacity(0.2),
          width: isTarget ? 2 : 1,
        ),
        boxShadow: isTarget
            ? [BoxShadow(color: AppColors.primary.withOpacity(0.4), blurRadius: 6)]
            : null,
      ),
      alignment: Alignment.center,
      child: Text(
        keyLabel,
        style: TextStyle(
          color: isTarget ? Colors.white : Colors.white.withOpacity(0.5),
          fontSize: 12,
          fontWeight: isTarget ? FontWeight.bold : FontWeight.normal,
        ),
      ),
    );
  }
}
