import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsState extends Equatable {
  final bool soundEnabled;
  final int soundVolume;
  final String themeId;

  const SettingsState({
    this.soundEnabled = true,
    this.soundVolume = 8,
    this.themeId = 'default',
  });

  SettingsState copyWith({
    bool? soundEnabled,
    int? soundVolume,
    String? themeId,
  }) {
    return SettingsState(
      soundEnabled: soundEnabled ?? this.soundEnabled,
      soundVolume: soundVolume ?? this.soundVolume,
      themeId: themeId ?? this.themeId,
    );
  }

  @override
  List<Object?> get props => [soundEnabled, soundVolume, themeId];
}

class SettingsCubit extends Cubit<SettingsState> {
  static const _keySoundEnabled = 'sound_enabled';
  static const _keySoundVolume = 'sound_volume';
  static const _keyThemeId = 'theme_id';

  SettingsCubit() : super(const SettingsState());

  Future<void> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    emit(SettingsState(
      soundEnabled: prefs.getBool(_keySoundEnabled) ?? true,
      soundVolume: prefs.getInt(_keySoundVolume) ?? 8,
      themeId: prefs.getString(_keyThemeId) ?? 'default',
    ));
  }

  Future<void> toggleSound() async {
    final newValue = !state.soundEnabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keySoundEnabled, newValue);
    emit(state.copyWith(soundEnabled: newValue));
  }

  Future<void> setSoundVolume(int volume) async {
    final clampedVolume = volume.clamp(0, 10);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keySoundVolume, clampedVolume);
    emit(state.copyWith(soundVolume: clampedVolume));
  }

  Future<void> setTheme(String themeId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyThemeId, themeId);
    emit(state.copyWith(themeId: themeId));
  }
}
