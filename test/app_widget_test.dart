import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tembung_adventure_mobile/game/engine/data.dart';
import 'package:tembung_adventure_mobile/game/engine/encounters.dart';
import 'package:tembung_adventure_mobile/game/engine/types.dart';
import 'package:tembung_adventure_mobile/services/audio_service.dart';
import 'package:tembung_adventure_mobile/services/storage_service.dart';
import 'package:tembung_adventure_mobile/ui/app_shell.dart';
import 'package:tembung_adventure_mobile/ui/screens/fight_screen.dart';
import 'package:tembung_adventure_mobile/ui/screens/story_view.dart';

class _NoopAudioService extends AudioService {
  @override
  Future<void> init({bool muted = false}) async {}

  @override
  Future<void> setMuted(bool muted) async {}

  @override
  Future<void> setScene({
    required int? stageIndex,
    required bool subdued,
    required bool inLobby,
  }) async {}

  @override
  Future<void> playLobby() async {}

  @override
  Future<void> pauseAll() async {}

  @override
  Future<void> resumeIfNeeded() async {}

  @override
  void playEvent(BrawlEvent event, FighterId fighter, int stageIndex) {}

  @override
  Future<void> dispose() async {}
}

void main() {
  testWidgets('navigates Home -> Select -> Map -> Settings on landscape phone without overflow',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(844, 390);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({});
    final storage = await StorageService.create();

    await tester.pumpWidget(
      TembungAdventureApp(
        storage: storage,
        audio: _NoopAudioService(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('DELI SERDANG'), findsOneWidget);
    expect(find.text('MULAI CERITA'), findsOneWidget);

    await tester.tap(find.text('MULAI CERITA'));
    await tester.pumpAndSettle();

    expect(find.text('PILIH PAHLAWAN'), findsOneWidget);
    expect(find.text('Ahmad'), findsOneWidget);
    expect(find.text('Fatih'), findsOneWidget);

    await tester.tap(find.text('Ahmad'));
    await tester.pumpAndSettle();

    expect(find.text('PETA CERITA'), findsOneWidget);
    expect(find.text('Simpang Beo'), findsOneWidget);
    expect(find.text('Jagoan'), findsOneWidget);

    await tester.tap(find.text('Petarung'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kembali'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Pengaturan'));
    await tester.pumpAndSettle();

    expect(find.text('PENGATURAN'), findsOneWidget);
    expect(find.text('Musik dan SFX'), findsOneWidget);
    expect(find.text('Reset Progres Lokal'), findsOneWidget);
  });

  testWidgets('opens Musim 2 at Kopdes and shows the ending after stage 10', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(568, 320);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({
      'gema-progress-raka': firstSeasonStageCount,
      'tembung-difficulty': 'veryHard',
    });
    final storage = await StorageService.create();
    await tester.pumpWidget(TembungAdventureApp(
      storage: storage,
      audio: _NoopAudioService(),
    ));
    await tester.ensureVisible(find.text('MULAI CERITA'));
    await tester.tap(find.text('MULAI CERITA'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ahmad'));
    await tester.pumpAndSettle();

    expect(find.text('Abang Abangan Koncet'), findsOneWidget);
    expect(find.text('Kopdes Merah Putih'), findsOneWidget);
    expect(find.text('TERBUKA · MULAI'), findsOneWidget);
    expect(find.text('TERKUNCI'), findsNWidgets(4));
    await tester.tap(find.text('Penggilingan Padi'));
    await tester.pumpAndSettle();
    expect(find.text('PETA CERITA'), findsOneWidget);

    await tester.tap(find.text('Musim 1'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kualanamu'));
    await tester.pumpAndSettle();

    for (var stage = firstSeasonStageCount - 1; stage < stages.length; stage++) {
      final story = tester.widget<StoryView>(find.byType(StoryView));
      expect(story.scene.stageImage, stages[stage].image);
      await tester.tap(find.text('Lewati adegan'));
      await tester.pump();

      // The engine tests exercise the fight. Report a victory here to check navigation.
      var fight = tester.widget<FightScreen>(find.byType(FightScreen));
      expect(fight.stageIndex, stage);
      expect(fight.difficulty, Difficulty.veryHard);
      if (stage == firstSeasonStageCount) {
        fight.onFinish(false, miniBossWave);
        await tester.pumpAndSettle();
        expect(find.textContaining(miniBosses[stage].name), findsOneWidget);
        expect(storage.loadProgress()[FighterId.raka], stage);
        await tester.tap(find.text('ULANGI STAGE'));
        await tester.pump();
        fight = tester.widget<FightScreen>(find.byType(FightScreen));
      }
      fight.onFinish(true, mainBossWave);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Lewati adegan'));
      await tester.pumpAndSettle();

      expect(storage.loadProgress()[FighterId.raka], stage + 1);
      final isFinalStage = stage == stages.length - 1;
      expect(find.text('LIHAT ENDING'), isFinalStage ? findsOneWidget : findsNothing);
      final next = switch (stage) {
        _ when stage == firstSeasonStageCount - 1 => 'LANJUT MUSIM 2',
        _ when isFinalStage => 'LIHAT ENDING',
        _ => 'TEMPAT BERIKUTNYA',
      };
      await tester.tap(find.text(next));
      await tester.pumpAndSettle();
    }

    expect(find.text('MUSIM 2 / TAMAT'), findsOneWidget);
    expect(find.text(endings[FighterId.raka]!), findsOneWidget);
  });
}
