import 'dart:async';
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/entities/progress.dart';
import '../../../domain/repositories/points_repository.dart';
import '../../../domain/repositories/progress_repository.dart';
import 'typing_event.dart';
import 'typing_state.dart';

class TypingBloc extends Bloc<TypingEvent, TypingSessionState> {
  final ProgressRepository _progressRepository;
  final PointsRepository _pointsRepository;
  StreamSubscription<void>? _timerSubscription;

  TypingBloc(this._progressRepository, this._pointsRepository) : super(const TypingSessionState()) {
    on<TypingSessionStarted>(_onSessionStarted);
    on<TypingInputChanged>(_onInputChanged);
    on<TypingSessionPaused>(_onSessionPaused);
    on<TypingSessionResumed>(_onSessionResumed);
    on<TypingSessionCompleted>(_onSessionCompleted);
    on<TypingSessionCancelled>(_onSessionCancelled);
    on<TypingTimerTicked>(_onTimerTicked);
  }

  void _startTimer() {
    _timerSubscription?.cancel();
    _timerSubscription = Stream.periodic(const Duration(milliseconds: 100))
        .listen((_) => add(const TypingTimerTicked()));
  }

  void _stopTimer() {
    _timerSubscription?.cancel();
    _timerSubscription = null;
  }

  @override
  Future<void> close() {
    _stopTimer();
    return super.close();
  }

  void _onTimerTicked(TypingTimerTicked event, Emitter<TypingSessionState> emit) {
    if (state.status != TypingSessionStatus.inProgress) return;
    final now = DateTime.now().millisecondsSinceEpoch;
    final elapsed = now - state.startTimeMs;
    emit(state.copyWith(elapsedMs: elapsed));
  }

  Future<void> _onSessionStarted(
    TypingSessionStarted event,
    Emitter<TypingSessionState> emit,
  ) async {
    emit(state.copyWith(status: TypingSessionStatus.loading));

    try {
      final levelData = await _loadLevelContent(event.moduleType, event.level);

      final now = DateTime.now().millisecondsSinceEpoch;

      // Load additional state fields for poetry and essay modules
      List<Map<String, dynamic>> essayWordChips = [];
      String chineseText = '';
      List<int> pinyinCharIndices = [];

      if (event.moduleType == 'poetry') {
        chineseText = levelData.chineseText;
        pinyinCharIndices = levelData.pinyinCharIndices;
      } else if (event.moduleType == 'english_essays') {
        essayWordChips = levelData.essayWordChips;
      }

      emit(state.copyWith(
        status: TypingSessionStatus.inProgress,
        characterId: event.characterId,
        moduleType: event.moduleType,
        level: event.level,
        targetText: levelData.content,
        currentInput: '',
        correctChars: 0,
        incorrectChars: 0,
        totalChars: levelData.content.length,
        startTimeMs: now,
        elapsedMs: 0,
        isChineseMode: event.moduleType == 'poetry',
        pinyinTargets: const [],
        currentPinyinIndex: 0,
        targetKeys: levelData.targetKeys,
        essayWordChips: essayWordChips,
        chineseText: chineseText,
        pinyinCharIndices: pinyinCharIndices,
      ));
      _startTimer();
    } on Exception catch (e) {
      emit(state.copyWith(
        status: TypingSessionStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  void _onInputChanged(
    TypingInputChanged event,
    Emitter<TypingSessionState> emit,
  ) {
    if (state.status != TypingSessionStatus.inProgress) return;

    final input = event.input;
    final target = state.targetText;
    final moduleType = state.moduleType;

    // english_words: user types letters only, spaces are auto-skipped.
    // target has already been space-joined by _getEnglishWordContent.
    final effectiveInput = (moduleType == 'english_words')
        ? input.replaceAll(' ', '')
        : input;
    final effectiveTarget = (moduleType == 'english_words')
        ? target.replaceAll(' ', '')
        : target;

    // beginner: validate against targetKeys sequence, ignore spaces/enter.
    if (moduleType == 'beginner') {
      int correct = 0;
      int incorrect = 0;
      int keyIdx = 0;
      int combo = 0;
      int maxCombo = state.maxCombo;

      for (int i = 0; i < effectiveInput.length; i++) {
        final ch = effectiveInput[i];
        if (ch == ' ' || ch == '\n' || ch == '\t') continue;
        if (keyIdx >= state.targetKeys.length) break;
        if (ch == state.targetKeys[keyIdx]) {
          correct++;
          combo++;
        } else {
          incorrect++;
          combo = 0;
        }
        if (combo > maxCombo) maxCombo = combo;
        keyIdx++;
      }

      // Session completes only when ALL characters in words have been typed.
      final totalTyped = correct + incorrect;
      if (totalTyped >= state.totalChars) {
        add(const TypingSessionCompleted());
        return;
      }
      emit(state.copyWith(
        currentInput: input,
        correctChars: correct,
        incorrectChars: incorrect,
        currentPinyinIndex: keyIdx,
        maxCombo: maxCombo,
      ));
      return;
    }

    // All other modules: char-by-char validation against target.
    int correct = 0;
    int incorrect = 0;
    int combo = 0;
    int maxCombo = state.maxCombo;

    final charsToCheck = effectiveInput.length < effectiveTarget.length
        ? effectiveInput.length
        : effectiveTarget.length;
    for (int i = 0; i < charsToCheck; i++) {
      if (effectiveInput[i] == effectiveTarget[i]) {
        correct++;
        combo++;
      } else {
        incorrect++;
        combo = 0;
      }
      if (combo > maxCombo) maxCombo = combo;
    }

    if (effectiveInput.length >= effectiveTarget.length) {
      add(const TypingSessionCompleted());
      return;
    }

    emit(state.copyWith(
      currentInput: input,
      correctChars: correct,
      incorrectChars: incorrect,
      currentPinyinIndex: correct + incorrect,
      maxCombo: maxCombo,
    ));
  }

  void _onSessionPaused(
    TypingSessionPaused event,
    Emitter<TypingSessionState> emit,
  ) {
    _stopTimer();
    emit(state.copyWith(status: TypingSessionStatus.paused));
  }

  void _onSessionResumed(
    TypingSessionResumed event,
    Emitter<TypingSessionState> emit,
  ) {
    emit(state.copyWith(status: TypingSessionStatus.inProgress));
    _startTimer();
  }

  Future<void> _onSessionCompleted(
    TypingSessionCompleted event,
    Emitter<TypingSessionState> emit,
  ) async {
    final finalElapsedMs = state.startTimeMs > 0
        ? DateTime.now().millisecondsSinceEpoch - state.startTimeMs
        : state.elapsedMs;
    final elapsedSeconds = finalElapsedMs / 1000;
    final minutes = elapsedSeconds / 60;

    final wpm = minutes > 0 ? ((state.correctChars / 5) / minutes).round() : 0;
    final total = state.correctChars + state.incorrectChars;
    final accuracy = total > 0 ? (state.correctChars / total) * 100 : 0.0;

    final baseScore = state.correctChars * 10;
    final speedBonus = (wpm * 2).clamp(0, 200);
    final accuracyBonus = (accuracy * 2).round();
    final score = baseScore + speedBonus + accuracyBonus;
    final earnedPoints = accuracy >= 80 ? (score / 10).round() : 0;

    _stopTimer();
    emit(state.copyWith(
      status: TypingSessionStatus.completed,
      elapsedMs: finalElapsedMs,
      score: score,
      wpm: wpm,
      accuracy: accuracy,
      earnedPoints: earnedPoints,
    ));

    if (state.characterId != null && state.moduleType != null && state.level != null) {
      try {
        final progress = Progress(
          characterId: state.characterId!,
          moduleType: state.moduleType!,
          level: state.level!,
          unlocked: 1,
          completed: accuracy >= 80 ? 1 : 0,
          bestScore: score,
          bestWpm: wpm,
          bestAccuracy: accuracy,
          totalKeyCount: state.correctChars + state.incorrectChars,
          totalCharCount: state.correctChars,
          totalTimeMs: finalElapsedMs,
          attemptCount: 1,
          updatedAt: DateTime.now(),
        );
        await _progressRepository.saveProgress(progress);

        if (accuracy >= 80) {
          await _progressRepository.unlockNextLevel(
            state.characterId!,
            state.moduleType!,
            state.level!,
          );
          // Award points for completing level
          final earnedPoints = (score / 10).round();
          await _pointsRepository.addPoints(
            state.characterId!,
            earnedPoints,
            '通关${state.moduleType}第${(state.level! + 1)}关',
          );
        }
      } on Exception {
        // Silently fail progress saving
      }
    }
  }

  void _onSessionCancelled(
    TypingSessionCancelled event,
    Emitter<TypingSessionState> emit,
  ) {
    emit(const TypingSessionState());
  }

  Future<({String content, List<String> targetKeys, List<String> keysDescription, List<Map<String, dynamic>> essayWordChips, String chineseText, List<int> pinyinCharIndices})> _loadLevelContent(String moduleType, int level) async {
    switch (moduleType) {
      case 'beginner':
        return await _getBeginnerContent(level);
      case 'english_words':
        return (content: await _getEnglishWordContent(level), targetKeys: <String>[], keysDescription: <String>[], essayWordChips: <Map<String, dynamic>>[], chineseText: '', pinyinCharIndices: <int>[]);
      case 'pinyin':
        return (content: await _getPinyinContent(level), targetKeys: <String>[], keysDescription: <String>[], essayWordChips: <Map<String, dynamic>>[], chineseText: '', pinyinCharIndices: <int>[]);
      case 'poetry':
        return await _getPoetryContent(level);
      case 'english_essays':
        return await _getEssayContent(level);
      default:
        return (content: 'Hello World', targetKeys: <String>[], keysDescription: <String>[], essayWordChips: <Map<String, dynamic>>[], chineseText: '', pinyinCharIndices: <int>[]);
    }
  }

  Future<({String content, List<String> targetKeys, List<String> keysDescription, List<Map<String, dynamic>> essayWordChips, String chineseText, List<int> pinyinCharIndices})> _getBeginnerContent(int level) async {
    try {
      final jsonStr = await rootBundle.loadString('assets/data/keyboard_keys.json');
      final json = jsonDecode(jsonStr);
      final levels = json['levels'] as List;
      final index = (level - 1).clamp(0, levels.length - 1);
      final levelData = levels[index];
      final words = levelData['words'] as List;
      final keys = List<String>.from(levelData['keys'] ?? []);
      final desc = levelData['description'] as String? ?? '';
      return (
        content: words.join(''),
        targetKeys: keys,
        keysDescription: desc.isNotEmpty ? [desc] : <String>[],
        essayWordChips: <Map<String, dynamic>>[],
        chineseText: '',
        pinyinCharIndices: <int>[],
      );
    } catch (e) {
      const keys = ['FJ', 'DK', 'SL', 'A;', 'FD', 'GH', 'TR', 'EY', 'UI', 'OP', 'QZ', 'BN'];
      final pair = keys[(level - 1).clamp(0, keys.length - 1)];
      return (
        content: pair.padRight(14, pair[0]),
        targetKeys: pair.split(''),
        keysDescription: <String>[],
        essayWordChips: <Map<String, dynamic>>[],
        chineseText: '',
        pinyinCharIndices: <int>[],
      );
    }
  }

  Future<String> _getEnglishWordContent(int level) async {
    try {
      final jsonStr = await rootBundle.loadString('assets/data/english_words.json');
      final json = jsonDecode(jsonStr);
      final grades = json['grades'] as List;
      int index = level - 1;
      for (final grade in grades) {
        final levels = grade['levels'] as List;
        if (index < levels.length) {
          final words = levels[index]['words'] as List;
          return words.join(' '); // keep spaces between words for visual separation
        }
        index -= levels.length;
      }
      // Fallback: wrap around
      final grade0 = grades[0];
      final levels0 = grade0['levels'] as List;
      final words0 = levels0[0]['words'] as List;
      return words0.join('');
    } catch (e) {
      return 'cat dog bird fish tree sun moon star book desk';
    }
  }

  Future<String> _getPinyinContent(int level) async {
    try {
      final jsonStr = await rootBundle.loadString('assets/data/pinyin.json');
      final json = jsonDecode(jsonStr);
      final levels = json['levels'] as List;
      final index = (level - 1).clamp(0, levels.length - 1);
      final syllables = levels[index]['syllables'] as List;
      return syllables.join('');
    } catch (e) {
      return 'a o e i u';
    }
  }

  /// Loads essay content: targetText = words joined WITHOUT spaces (user types letters only).
  /// essayWordChips records each word's start/end character offset in the joined string,
  /// so the UI can render visual word chips without spaces while still tracking positions.
  Future<({String content, List<String> targetKeys, List<String> keysDescription, List<Map<String, dynamic>> essayWordChips, String chineseText, List<int> pinyinCharIndices})> _getEssayContent(int level) async {
    try {
      final jsonStr = await rootBundle.loadString('assets/data/english_essays.json');
      final json = jsonDecode(jsonStr);
      final essays = json['essays'] as List;
      final index = (level - 1).clamp(0, essays.length - 1);
      final content = essays[index]['content'] as String;

      // Build word boundaries: {word, startOffset, endOffset}
      // targetText = content with spaces removed
      final joinedContent = content.replaceAll(' ', '');
      final chips = <Map<String, dynamic>>[];
      int offset = 0;
      for (final word in content.split(' ')) {
        if (word.isEmpty) {
          offset++; // skip the space char
          continue;
        }
        chips.add({'word': word, 'startOffset': offset, 'endOffset': offset + word.length});
        offset += word.length;
      }

      return (
        content: joinedContent,
        targetKeys: <String>[],
        keysDescription: <String>[],
        essayWordChips: chips,
        chineseText: '',
        pinyinCharIndices: <int>[],
      );
    } catch (e) {
      return (
        content: 'Thesunwassetbehindthemountains,paintingtheskyinshadesoforangeandpink.',
        targetKeys: <String>[],
        keysDescription: <String>[],
        essayWordChips: <Map<String, dynamic>>[],
        chineseText: '',
        pinyinCharIndices: <int>[],
      );
    }
  }

  /// Loads poetry content: targetText = pinyin string WITHOUT spaces.
  /// chineseText = original Chinese characters (for UI display).
  /// pinyinCharIndices = list of char offsets in targetText for each Chinese char.
  /// isChineseMode = true; _onInputChanged validates pinyin char-by-char.
  Future<({String content, List<String> targetKeys, List<String> keysDescription, List<Map<String, dynamic>> essayWordChips, String chineseText, List<int> pinyinCharIndices})> _getPoetryContent(int level) async {
    try {
      final jsonStr = await rootBundle.loadString('assets/data/poetry.json');
      final json = jsonDecode(jsonStr);
      final poems = json['poems'] as List;
      final index = (level - 1).clamp(0, poems.length - 1);
      final poem = poems[index];
      final chinese = poem['text'] as String;
      // pinyin field may be a List or wrong type — validate before using
      final rawPinyin = poem['pinyin'];
      final pinyinWithSpaces = (rawPinyin is String) ? rawPinyin : chinese;
      final pinyin = pinyinWithSpaces.replaceAll(' ', '');

      // Build pinyinCharIndices: for each Chinese character, record the char offset in pinyin string
      // where its pinyin begins.
      final indices = _buildPinyinCharIndices(chinese, pinyinWithSpaces);

      return (
        content: pinyin,
        targetKeys: <String>[],
        keysDescription: <String>[],
        essayWordChips: <Map<String, dynamic>>[],
        chineseText: chinese,
        pinyinCharIndices: indices,
      );
    } catch (e) {
      return (
        content: 'chuangqianmingyueguangyishidishangshuangjutouwangmingyueditousixianguxiang',
        targetKeys: <String>[],
        keysDescription: <String>[],
        essayWordChips: <Map<String, dynamic>>[],
        chineseText: '床前明月光，疑是地上霜。举头望明月，低头思故乡。',
        pinyinCharIndices: List.generate(20, (i) => i * 4),
      );
    }
  }

  /// Builds a list of character offsets in the space-removed pinyin string
  /// for each Chinese character in the text.
  /// e.g., chinese="咏鹅", pinyinWithSpaces="yong e" → [0, 5] (yong=chars 0-4, e=char 5 in condensed)
  /// e.g., chinese="床前明月光", pinyinWithSpaces="chuang qian ming yue guang" → [0, 6, 10, 14, 17]
  List<int> _buildPinyinCharIndices(String text, String pinyinWithSpaces) {
    final indices = <int>[];
    final syllables = pinyinWithSpaces.split(' ');
    final len = text.length;

    for (int idx = 0; idx < len; idx++) {
      final code = text.codeUnitAt(idx);
      // Only map real CJK characters (not fullwidth punctuation like ，。)
      if (code < 0x4E00 || code > 0x9FFF) continue;

      int syllableIdx = indices.length;
      while (syllableIdx < syllables.length) {
        final syl = syllables[syllableIdx];
        if (syl.isNotEmpty) {
          final sylCode = syl.codeUnitAt(0);
          if (sylCode >= 0x4E00 && sylCode <= 0x9FFF) {
            // CJK = punctuation syllable, skip
            syllableIdx++;
          } else {
            break;
          }
        } else {
          syllableIdx++;
        }
      }

      if (syllableIdx >= syllables.length) break;

      int pos = 0;
      for (int i = 0; i < syllableIdx; i++) {
        final s = syllables[i];
        if (s.isNotEmpty) {
          final sCode = s.codeUnitAt(0);
          if (!(sCode >= 0x4E00 && sCode <= 0x9FFF)) {
            pos += s.length;
          }
        }
      }
      indices.add(pos);
    }
    return indices;
  }
}
