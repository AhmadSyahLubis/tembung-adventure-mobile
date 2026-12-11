import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tembung_adventure_mobile/game/engine/types.dart';
import 'package:tembung_adventure_mobile/services/audio_service.dart';
import 'package:tembung_adventure_mobile/services/storage_service.dart';
import 'package:tembung_adventure_mobile/ui/app_shell.dart';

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
}
