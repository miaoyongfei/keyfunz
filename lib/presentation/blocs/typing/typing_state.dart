import 'package:equatable/equatable.dart';

enum TypingSessionStatus { initial, loading, inProgress, paused, completed, error }

class TypingSessionState extends Equatable {
  final TypingSessionStatus status;
  final int? characterId;
  final String? moduleType;
  final int? level;
  final String targetText;
  final String currentInput;
  final int correctChars;
  final int incorrectChars;
  final int totalChars; // total chars to type in this session (for all modules)
  final int startTimeMs;
  final int elapsedMs;
  final int? score;
  final int? wpm;
  final double? accuracy;
  final int? earnedPoints; // points awarded on completion (accuracy >= 80%)
  final int maxCombo; // best combo streak in current session
  final String? errorMessage;
  final bool isChineseMode;
  final List<String> pinyinTargets;
  final int currentPinyinIndex;
  /// For beginner module: the specific keys being practiced (e.g. ['f','j'])
  final List<String> targetKeys;
  /// For essay module: word boundary list [{word, startOffset, endOffset}].
  /// Used by UI to render words without spaces while still tracking char positions.
  final List<Map<String, dynamic>> essayWordChips;
  /// For poetry module: the original Chinese text to display.
  /// targetText holds the pinyin string (no spaces); this holds the Chinese for display.
  final String chineseText;
  /// For poetry module: list of char-index offsets for each Chinese character.
  /// pinyinCharIndices[i] = the character offset in targetText where the i-th Chinese char's pinyin starts.
  /// Used by UI to map typed pinyin position → which Chinese chars to color green.
  final List<int> pinyinCharIndices;

  const TypingSessionState({
    this.status = TypingSessionStatus.initial,
    this.characterId,
    this.moduleType,
    this.level,
    this.targetText = '',
    this.currentInput = '',
    this.correctChars = 0,
    this.incorrectChars = 0,
    this.totalChars = 0,
    this.startTimeMs = 0,
    this.elapsedMs = 0,
    this.score,
    this.wpm,
    this.accuracy,
    this.earnedPoints,
    this.maxCombo = 0,
    this.errorMessage,
    this.isChineseMode = false,
    this.pinyinTargets = const [],
    this.currentPinyinIndex = 0,
    this.targetKeys = const [],
    this.essayWordChips = const [],
    this.chineseText = '',
    this.pinyinCharIndices = const [],
  });

  TypingSessionState copyWith({
    TypingSessionStatus? status,
    int? characterId,
    String? moduleType,
    int? level,
    String? targetText,
    String? currentInput,
    int? correctChars,
    int? incorrectChars,
    int? totalChars,
    int? startTimeMs,
    int? elapsedMs,
    int? score,
    int? wpm,
    double? accuracy,
    int? earnedPoints,
    int? maxCombo,
    String? errorMessage,
    bool? isChineseMode,
    List<String>? pinyinTargets,
    int? currentPinyinIndex,
    List<String>? targetKeys,
    List<Map<String, dynamic>>? essayWordChips,
    String? chineseText,
    List<int>? pinyinCharIndices,
  }) {
    return TypingSessionState(
      status: status ?? this.status,
      characterId: characterId ?? this.characterId,
      moduleType: moduleType ?? this.moduleType,
      level: level ?? this.level,
      targetText: targetText ?? this.targetText,
      currentInput: currentInput ?? this.currentInput,
      correctChars: correctChars ?? this.correctChars,
      incorrectChars: incorrectChars ?? this.incorrectChars,
      totalChars: totalChars ?? this.totalChars,
      startTimeMs: startTimeMs ?? this.startTimeMs,
      elapsedMs: elapsedMs ?? this.elapsedMs,
      score: score ?? this.score,
      wpm: wpm ?? this.wpm,
      accuracy: accuracy ?? this.accuracy,
      earnedPoints: earnedPoints ?? this.earnedPoints,
      maxCombo: maxCombo ?? this.maxCombo,
      errorMessage: errorMessage ?? this.errorMessage,
      isChineseMode: isChineseMode ?? this.isChineseMode,
      pinyinTargets: pinyinTargets ?? this.pinyinTargets,
      currentPinyinIndex: currentPinyinIndex ?? this.currentPinyinIndex,
      targetKeys: targetKeys ?? this.targetKeys,
      essayWordChips: essayWordChips ?? this.essayWordChips,
      chineseText: chineseText ?? this.chineseText,
      pinyinCharIndices: pinyinCharIndices ?? this.pinyinCharIndices,
    );
  }

  @override
  List<Object?> get props => [
        status,
        characterId,
        moduleType,
        level,
        targetText,
        currentInput,
        correctChars,
        incorrectChars,
        totalChars,
        startTimeMs,
        elapsedMs,
        score,
        wpm,
        accuracy,
        earnedPoints,
        maxCombo,
        errorMessage,
        isChineseMode,
        pinyinTargets,
        currentPinyinIndex,
        targetKeys,
        essayWordChips,
        chineseText,
        pinyinCharIndices,
      ];
}
