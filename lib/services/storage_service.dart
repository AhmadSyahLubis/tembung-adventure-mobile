import 'dart:math' as math;
import 'package:shared_preferences/shared_preferences.dart';
import '../game/engine/data.dart';
import '../game/engine/difficulty.dart';
import '../game/engine/types.dart';

class StorageService {
  static const String _progressPrefix = 'gema-progress-';
  static const String _difficultyKey = 'tembung-difficulty';
  static const String _mutedKey = 'gema-muted';
  static const String _hapticsKey = 'tembung-haptics';

  final SharedPreferences _prefs;

  StorageService(this._prefs);

  static Future<StorageService> create() async {
    final prefs = await SharedPreferences.getInstance();
    return StorageService(prefs);
  }

  Map<FighterId, int> loadProgress() {
    final result = <FighterId, int>{};
    for (final id in fighterOrder) {
      final raw = _prefs.getInt('$_progressPrefix${id.name}') ?? 0;
      result[id] = math.max(0, math.min(stages.length, raw));
    }
    return result;
  }

  Future<void> saveProgress(FighterId id, int clearedCount) async {
    final clamped = math.max(0, math.min(stages.length, clearedCount));
    await _prefs.setInt('$_progressPrefix${id.name}', clamped);
  }

  Future<void> resetAllProgress() async {
    for (final id in fighterOrder) {
      await _prefs.setInt('$_progressPrefix${id.name}', 0);
    }
    final currentDiff = _prefs.getString(_difficultyKey);
    if (currentDiff == Difficulty.veryHard.name) {
      await _prefs.setString(_difficultyKey, Difficulty.normal.name);
    }
  }

  Difficulty loadDifficulty(int maxCleared) {
    final saved = _prefs.getString(_difficultyKey);
    final allowed = availableDifficulties(maxCleared, stages.length);
    for (final level in allowed) {
      if (level.name == saved) return level;
    }
    return Difficulty.normal;
  }

  Future<void> saveDifficulty(Difficulty difficulty) async {
    await _prefs.setString(_difficultyKey, difficulty.name);
  }

  bool loadMuted() => _prefs.getBool(_mutedKey) ?? false;

  Future<void> saveMuted(bool muted) async {
    await _prefs.setBool(_mutedKey, muted);
  }

  bool loadHapticsEnabled() => _prefs.getBool(_hapticsKey) ?? true;

  Future<void> saveHapticsEnabled(bool enabled) async {
    await _prefs.setBool(_hapticsKey, enabled);
  }
}
