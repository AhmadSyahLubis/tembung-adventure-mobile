import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tembung_adventure_mobile/game/engine/data.dart';
import 'package:tembung_adventure_mobile/game/engine/types.dart';
import 'package:tembung_adventure_mobile/services/storage_service.dart';

void main() {
  group('StorageService', () {
    test('persists per-fighter stage progress, difficulty unlock, mute, and haptics locally', () async {
      SharedPreferences.setMockInitialValues({});
      final storage = await StorageService.create();

      final initial = storage.loadProgress();
      for (final id in fighterOrder) {
        expect(initial[id], 0);
      }
      expect(storage.loadDifficulty(0), Difficulty.normal);
      expect(storage.loadMuted(), isFalse);
      expect(storage.loadHapticsEnabled(), isTrue);

      await storage.saveProgress(FighterId.raka, 5);
      await storage.saveDifficulty(Difficulty.veryHard);
      await storage.saveMuted(true);
      await storage.saveHapticsEnabled(false);

      expect(storage.loadProgress()[FighterId.raka], 5);
      expect(storage.loadDifficulty(4), Difficulty.normal);
      expect(storage.loadDifficulty(5), Difficulty.veryHard);
      expect(storage.loadMuted(), isTrue);
      expect(storage.loadHapticsEnabled(), isFalse);

      await storage.resetAllProgress();
      expect(storage.loadProgress()[FighterId.raka], 0);
      expect(storage.loadDifficulty(0), Difficulty.normal);
    });
  });
}
