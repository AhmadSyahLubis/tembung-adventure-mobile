import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:tembung_adventure_mobile/game/engine/animation_helpers.dart';
import 'package:tembung_adventure_mobile/game/engine/brawl.dart';
import 'package:tembung_adventure_mobile/game/engine/data.dart';
import 'package:tembung_adventure_mobile/game/engine/encounters.dart';
import 'package:tembung_adventure_mobile/game/engine/hero_sprite_framing.dart';
import 'package:tembung_adventure_mobile/game/engine/story.dart';
import 'package:tembung_adventure_mobile/game/engine/types.dart';

void main() {
  group('story and bundled offline assets', () {
    test(
      'anchors all five airborne sprites and reverses the takeoff frames',
      () {
        final framing = HeroSpriteFraming.fromJson(
          File(heroSpriteFramingAsset).readAsStringSync(),
        );
        final jumps = [
          (1312.0, 1097),
          (1312.0, 1149),
          (1199.0, 1006),
          (1293.0, 1036),
          (569.0, 567),
        ];
        for (final (index, id) in fighterOrder.indexed) {
          final (height, bootY) = jumps[index];
          final pose = framing.geometry(id, HeroAnimation.jump, height);
          expect(pose.originY * height, closeTo(bootY, 0.000001));
        }
        final heights = [
          0.01,
          5.0,
          10.0,
          15.0,
          20.0,
          25.0,
          29.0,
          80.0,
          29.0,
          25.0,
          20.0,
          15.0,
          10.0,
          5.0,
          0.01,
          0.0,
        ];
        expect(heights.map(framing.jumpTransitionFrame), [
          0,
          1,
          2,
          3,
          4,
          5,
          null,
          null,
          null,
          5,
          4,
          3,
          2,
          1,
          0,
          null,
        ]);
      },
    );

    test('builds complete story scenes across all stages, heroes, and beats', () {
      for (int stage = 0; stage < stages.length; stage++) {
        for (final hero in fighterOrder) {
          for (final beat in StoryBeat.values) {
            final scene = getStoryScene(stage, hero, beat);
            expect(scene.title, isNotEmpty);
            expect(scene.kicker, isNotEmpty);
            expect(scene.lines, isNotEmpty);
            expect(File(scene.stageImage).existsSync(), isTrue,
                reason: 'Missing stage image ${scene.stageImage}');
            for (final line in scene.lines) {
              expect(line.text, isNotEmpty);
              if (line.portrait != null) {
                expect(File(line.portrait!).existsSync(), isTrue,
                    reason: 'Missing story portrait ${line.portrait}');
              }
            }
          }
        }
      }
    });

    test('uses the same stage runner name in combat and after wave two', () {
      const couriers = [
        'Kurir Segel',
        'Pelari Gilingan',
        'Kurir Dinamo',
        'Pengintai Tambat',
        'Kurir Gudang',
      ];
      for (var stage = 0; stage < stages.length; stage++) {
        final expected = stage < firstSeasonStageCount
            ? 'Bocil Usil'
            : couriers[stage - firstSeasonStageCount];
        final state = createBrawl(FighterId.raka, stage);
        final runner = state.enemies.firstWhere((e) => e.kind == EnemyKind.bocil);
        final scene = getStoryScene(stage, FighterId.raka, StoryBeat.afterWave2);
        expect(runner.name, expected);
        expect(scene.lines.first.speaker, expected);
      }
    });

    test('introduces the mini-boss and main boss in encounter order', () {
      for (final (stage, mini) in miniBosses.indexed) {
        final miniEntrance = getStoryScene(stage, FighterId.raka, StoryBeat.miniBossEntrance);
        final bossEntrance = getStoryScene(stage, FighterId.raka, StoryBeat.bossEntrance);
        expect(miniEntrance.title, mini.name);
        expect(miniEntrance.lines.first.speaker, mini.name);
        expect(bossEntrance.title, bosses[stage].name);
        expect(bossEntrance.lines.first.speaker, mini.name);
        expect(bossEntrance.lines.first.defeated, isTrue);
        expect(bossEntrance.lines[1].speaker, bosses[stage].name);
      }
    });

    test('verifies all visual and offline audio assets exist on disk', () {
      expect(File('assets/fonts/barlow-condensed-black.ttf').existsSync(), isTrue);
      expect(File('assets/game/home/simpang-beo-cover.png').existsSync(), isTrue);
      expect(File('assets/game/audio/maju-lagi.mp3').existsSync(), isTrue);

      for (int s = 0; s < stages.length; s++) {
        expect(File('assets/game/audio/bgm/stage_$s.wav').existsSync(), isTrue);
        final crew = stages[s].enemyCrew;
        final paths = [
          stages[s].image,
          bosses[s].image,
          bosses[s].image.replaceAll('.png', '-moves.png'),
          bossDefeatArt(crew).atlas,
          bossDefeatArt(crew).portrait,
          'assets/game/enemies/skills/$crew.png',
          'assets/game/enemies/guard/$crew.png',
          'assets/game/effects/bosses/$crew.png',
          'assets/game/enemies/melee/$crew-punch.webp',
          'assets/game/enemies/melee/$crew-kick.webp',
          'assets/game/enemies/melee/$crew-rear.webp',
          'assets/game/enemies/crews/$crew/preman.png',
          'assets/game/enemies/crews/$crew/bocil.png',
          'assets/game/enemies/crews/$crew/preman-fall.png',
          'assets/game/enemies/crews/$crew/portrait.png',
          for (final file in [
            'portrait.png', 'moves.png', 'skills.png', 'guard.png',
            'punch.webp', 'kick.webp', 'rear.webp', 'fall.png', 'grounded.png',
          ])
            miniBossArt(crew, file),
        ];
        for (final p in paths) {
          expect(File(p).existsSync(), isTrue, reason: 'Missing $p');
        }
      }

      for (final id in fighterOrder) {
        final assetId = fighterAssetId(id);
        final paths = [
          fighters[id]!.portrait,
          heroJumpAsset(id),
          'assets/game/fighters/walk/$assetId.png',
          'assets/game/fighters/skills/$assetId.png',
          'assets/game/fighters/guard/$assetId.png',
          'assets/game/fighters/crouch/$assetId.webp',
          'assets/game/fighters/melee/$assetId-punch.webp',
          'assets/game/fighters/melee/$assetId-kick.webp',
          'assets/game/fighters/melee/$assetId-rear.webp',
          'assets/game/fighters/defeat/$assetId.webp',
          'assets/game/effects/fighters/$assetId.png',
        ];
        for (final p in paths) {
          expect(File(p).existsSync(), isTrue, reason: 'Missing $p');
        }
      }

      final requiredSfx = [
        'jump',
        'land_hero',
        'land_preman',
        'land_boss',
        'step',
        'guard',
        'hit',
        'ko',
        'flee',
        'wave',
        'charge_skill',
        'charge_ultimate',
        'punch_hero',
        'punch_boss',
        'kick_front_hero',
        'kick_high_hero',
        'kick_spin_hero',
        'kick_front_boss',
        'kick_high_boss',
        'kick_spin_boss',
        'attack_bocil',
        'attack_preman_special',
        'finisher_push',
        'finisher_stagger',
        'finisher_sweep',
      ];
      for (final name in requiredSfx) {
        expect(
          File('assets/game/audio/sfx/$name.wav').existsSync(),
          isTrue,
          reason: 'Missing sfx $name.wav',
        );
      }
    });
  });
}
