import 'package:flutter_test/flutter_test.dart';
import 'package:tembung_adventure_mobile/game/engine/abilities.dart';
import 'package:tembung_adventure_mobile/game/engine/animation_helpers.dart';
import 'package:tembung_adventure_mobile/game/engine/brawl.dart';
import 'package:tembung_adventure_mobile/game/engine/data.dart';
import 'package:tembung_adventure_mobile/game/engine/difficulty.dart';
import 'package:tembung_adventure_mobile/game/engine/encounters.dart';
import 'package:tembung_adventure_mobile/game/engine/input_hub.dart';
import 'package:tembung_adventure_mobile/game/engine/melee_motion.dart';
import 'package:tembung_adventure_mobile/game/engine/types.dart';

void main() {
  group('story brawl engine', () {
    test('plays the crouch frames down and back up with the same timing', () {
      final state = createBrawl(FighterId.raka, 0);
      final descent = <int>{};
      for (int tick = 0; tick < 15; tick++) {
        stepBrawl(state, 1 / 60, const Controls(crouch: true));
        descent.add(crouchFrame(state.hero.crouchProgress));
      }
      expect(state.hero.action, Move.crouch);
      expect(state.hero.crouchProgress, 1);
      expect(descent.toList(), [0, 1, 2, 3, 4, 5]);

      final ascent = <int>{};
      for (int tick = 0; tick < 15; tick++) {
        stepBrawl(state, 1 / 60, const Controls());
        ascent.add(crouchFrame(state.hero.crouchProgress));
      }
      expect(state.hero.action, Move.idle);
      expect(state.hero.crouchProgress, 0);
      expect(ascent.toList(), [5, 4, 3, 2, 1, 0]);

      stepBrawl(state, 0.2, const Controls(crouch: true));
      stepBrawl(state, 1 / 60, const Controls(crouch: true, jump: true));
      expect(state.hero.action, Move.jump);
      expect(state.hero.crouchProgress, 0);
    });

    test('alternates punch and kick sides independently while facing either way', () {
      for (final id in fighterOrder) {
        final state = createBrawl(id, 0);
        state.enemies = [state.enemies.first..x = 400..attackTimer = 99];
        state.hero.x = 350;

        final sequence = [
          (MeleeMove.punch, MeleeSide.lead, 1),
          (MeleeMove.kick, MeleeSide.lead, 1),
          (MeleeMove.punch, MeleeSide.rear, -1),
          (MeleeMove.kick, MeleeSide.rear, -1),
          (MeleeMove.punch, MeleeSide.lead, 1),
          (MeleeMove.kick, MeleeSide.lead, 1),
        ];

        for (final (move, side, facing) in sequence) {
          final target = state.enemies.first;
          target.x = state.hero.x + 55 * facing;
          target.hp = target.maxHp;
          stepBrawl(
            state,
            1 / 60,
            Controls(
              punch: move == MeleeMove.punch,
              kick: move == MeleeMove.kick,
            ),
          );
          expect(state.events.any((e) => e.type == BrawlEventType.attack), isFalse);
          stepBrawl(state, 0.21, const Controls());
          expect(
            state.events.any((e) =>
                e.type == BrawlEventType.attack &&
                e.source == EventSource.hero &&
                e.move == move.asMove &&
                e.meleeSide == side &&
                e.facing == facing),
            isTrue,
          );
          expect(
            target.hp,
            target.maxHp - (move == MeleeMove.punch ? 8 : 12),
          );
          stepBrawl(state, 0.3, const Controls());
        }
      }
    });

    test('alternates boss melee sides across all stages', () {
      for (int stage = 0; stage < stages.length; stage++) {
        final state = createBrawl(FighterId.bima, stage);
        state.wave = miniBossWave;
        state.phase = BrawlPhase.dialogue;
        advanceBrawl(state);
        final boss = state.enemies.first;
        boss.x = state.hero.x + 65;

        final cases = [
          (Move.punch, 3, MeleeSide.lead),
          (Move.kick, 5, MeleeSide.lead),
          (Move.punch, 3, MeleeSide.rear),
          (Move.kick, 5, MeleeSide.rear),
        ];

        for (final (move, count, side) in cases) {
          boss.attackTimer = 0;
          boss.attackCount = count;
          stepBrawl(state, 1 / 60, const Controls(guard: true));
          expect(state.events.any((e) => e.type == BrawlEventType.attack), isFalse);
          stepBrawl(state, 0.25, const Controls(guard: true));
          expect(
            state.events.any((e) =>
                e.type == BrawlEventType.attack &&
                e.kind == EnemyKind.boss &&
                e.move == move &&
                e.meleeSide == side),
            isTrue,
          );
          stepBrawl(state, 0.3, const Controls(guard: true));
        }
        expect(state.hero.hp, state.hero.maxHp);
      }
    });

    for (final (attackButton, attack) in [
      (TouchButton.punch, Move.punch),
      (TouchButton.kick, Move.kick),
    ]) {
      test('keeps directional movement during ${attack.name}', () {
        const tick = 1 / 60;
        final state = createBrawl(FighterId.raka, 0);
        final hero = state.hero;
        final input = InputHub();
        final startX = hero.x;

        input.setButton(TouchButton.right, true);
        stepBrawl(state, tick, input.read());
        final walkingX = hero.x;
        expect(walkingX, greaterThan(startX));

        input.tapButton(attackButton);
        stepBrawl(state, tick, input.read());
        expect(hero.action, attack);
        expect(hero.x, greaterThan(walkingX));
        expect(hero.x - walkingX, lessThan(walkingX - startX));

        final attackX = hero.x;
        stepBrawl(state, tick, input.read());
        expect(hero.action, attack);
        expect(hero.x, greaterThan(attackX));

        input.setButton(TouchButton.right, false);
        input.setButton(TouchButton.left, true);
        final turnX = hero.x;
        stepBrawl(state, tick, input.read());
        expect(hero.action, attack);
        expect(hero.x, lessThan(turnX));
        expect(hero.facing, 1);

        input.setButton(TouchButton.left, false);
        final stopX = hero.x;
        stepBrawl(state, tick, input.read());
        expect(hero.action, attack);
        expect(hero.x, stopX);
      });
    }

    test('winds up hero punch and hits once at contact frame', () {
      final state = createBrawl(FighterId.raka, 0);
      final preman = state.enemies.first
        ..x = state.hero.x + 55
        ..attackTimer = 99;
      state.enemies = [preman];

      stepBrawl(state, 1 / 60, const Controls(punch: true));
      expect(preman.hp, preman.maxHp);
      stepBrawl(state, 0.11, const Controls());
      expect(preman.hp, preman.maxHp - 8);
      expect(
        state.events
            .where((e) => e.type == BrawlEventType.attack && e.move == Move.punch),
        hasLength(1),
      );
      stepBrawl(state, 0.15, const Controls());
      expect(preman.hp, preman.maxHp - 8);
    });

    test('reads cross and rear kick from alternate sheet offsets', () {
      final punch = heroMelee(FighterId.raka, MeleeMove.punch, MeleeSide.rear);
      final kick = heroMelee(FighterId.raka, MeleeMove.kick, MeleeSide.rear);
      expect(
        meleeAtlasFrame(MeleeMove.punch, MeleeSide.rear, punch, punch.impactRemaining),
        4,
      );
      expect(
        meleeAtlasFrame(MeleeMove.kick, MeleeSide.rear, kick, kick.impactRemaining),
        12,
      );
    });

    test('triggers all three melee combo finishers', () {
      final combos = [
        (MeleeCombo.push, [MeleeMove.punch, MeleeMove.punch, MeleeMove.kick]),
        (MeleeCombo.stagger, [MeleeMove.punch, MeleeMove.kick, MeleeMove.punch]),
        (MeleeCombo.sweep, [MeleeMove.kick, MeleeMove.punch, MeleeMove.kick]),
      ];

      for (final (expected, moves) in combos) {
        final state = createBrawl(FighterId.raka, 0);
        final enemy = state.enemies.first
          ..x = state.hero.x + 55
          ..hp = 100
          ..attackTimer = 99;
        state.enemies = [enemy];
        final hub = InputHub();
        for (final m in moves) {
          hub.tapButton(m == MeleeMove.punch ? TouchButton.punch : TouchButton.kick);
        }
        bool sawFinisher = false;
        for (int i = 0; i < 90; i++) {
          stepBrawl(state, 1 / 60, hub.read());
          if (state.events.any((e) => e.finisher == expected)) {
            sawFinisher = true;
            break;
          }
        }
        expect(sawFinisher, isTrue, reason: 'Expected $expected finisher');
      }
    });

    test('gives Fatih radial wind burst pushing enemies on both sides', () {
      final state = createBrawl(FighterId.fatih, 0);
      final left = state.enemies[0]
        ..x = state.hero.x - 65
        ..attackTimer = 99;
      final right = state.enemies[1]
        ..x = state.hero.x + 65
        ..attackTimer = 99;
      state.enemies = [left, right];

      stepBrawl(state, 1 / 60, const Controls(special2: true));
      stepBrawl(state, 0.22, const Controls());
      expect(left.hp, lessThan(left.maxHp));
      expect(right.hp, lessThan(right.maxHp));
      expect(left.x, lessThan(state.hero.x - 65));
      expect(right.x, greaterThan(state.hero.x + 65));
    });

    test('light enemies drain meter and flee when their HP runs out', () {
      for (final stage in [0, firstSeasonStageCount]) {
        final state = createBrawl(FighterId.raka, stage);
        final runner = state.enemies.firstWhere((e) => e.kind == EnemyKind.bocil);
        state.enemies = [runner];
        final secondSeason = stage == firstSeasonStageCount;
        expect(runner.hp, secondSeason ? 22 : 1);
        expect(runner.maxHp, runner.hp);
        state.hero.meter = 40;
        runner.x = state.hero.x + 50;
        runner.attackTimer = 0;
        stepBrawl(state, 1 / 60, const Controls());
        expect(state.hero.meter, lessThan(40));

        void punch() {
          runner.x = state.hero.x + 50;
          stepBrawl(state, 1 / 60, const Controls(punch: true));
          stepBrawl(state, 0.4, const Controls());
        }

        punch();
        if (secondSeason) {
          expect(runner.hp, 14);
          expect(runner.fleeing, isFalse);
          punch();
          expect(runner.hp, 6);
          punch();
        }
        expect(runner.fleeing, isTrue);
        expect(runner.hp, 0);
        expect(runner.downTime, 0);
      }
    });

    test('selects season-specific courier runs and guard recoil', () {
      final state = createBrawl(FighterId.raka, 0);
      final runner = state.enemies.firstWhere((e) => e.kind == EnemyKind.bocil)
        ..fleeing = true
        ..actionTime = BOCIL_STARTLE_TIME - 0.01;
      expect(enemyPose(runner).frame, 5);
      expect(enemyPose(runner, isSecondSeason: true).frame, 5);

      runner.actionTime = BOCIL_STARTLE_TIME;
      final firstSeasonFrames = <int>[];
      final secondSeasonFrames = <int>[];
      for (var step = 0; step < 5; step++) {
        runner.walkDistance = step * 26.0;
        firstSeasonFrames.add(enemyPose(runner).frame);
        secondSeasonFrames.add(enemyPose(runner, isSecondSeason: true).frame);
      }
      expect(firstSeasonFrames, [1, 4, 2, 4, 1]);
      expect(secondSeasonFrames, [4, 7, 6, 7, 4]);

      final guard = state.enemies.first..action = EnemyAction.hurt;
      final firstSeasonHurt = enemyPose(guard);
      final secondSeasonHurt = enemyPose(guard, isSecondSeason: true);
      expect(firstSeasonHurt.frame, 0);
      expect(firstSeasonHurt.hasHurtPose, isFalse);
      expect(secondSeasonHurt.atlas, isTrue);
      expect(secondSeasonHurt.frame, 6);
      expect(secondSeasonHurt.hasHurtPose, isTrue);
    });

    test('progresses all five waves and unlocks veryHard only after clear', () {
      expect(availableDifficulties(4), isNot(contains(Difficulty.veryHard)));
      expect(availableDifficulties(5), contains(Difficulty.veryHard));

      final state = createBrawl(FighterId.raka, 0, Difficulty.easy);
      for (int wave = 1; wave <= mainBossWave; wave++) {
        expect(state.wave, wave);
        final kind = switch (wave) {
          miniBossWave => EnemyKind.miniBoss,
          mainBossWave => EnemyKind.boss,
          _ => EnemyKind.preman,
        };
        expect(state.enemies.first.kind, kind);
        for (final enemy in state.enemies) {
          enemy.hp = 0;
          enemy.downTime = 0.85;
        }
        stepBrawl(state, 1 / 60, const Controls());
        expect(state.phase, wave == mainBossWave ? BrawlPhase.victory : BrawlPhase.dialogue);
        advanceBrawl(state);
      }
      expect(bossSkills[0][AbilityId.ultimate]!.name, 'Badai Tugu');
    });

    test('each mini-boss fights solo with its own special and melee', () {
      expect(miniBosses.map((boss) => boss.name).toSet(), hasLength(stages.length));
      expect(miniBosses.map((boss) => boss.skill.name).toSet(), hasLength(stages.length));
      for (final (stage, profile) in miniBosses.indexed) {
        expect(bossSkills[stage].values.map((skill) => skill.shape),
            isNot(contains(profile.skill.shape)), reason: profile.name);
        final state = createBrawl(FighterId.raka, stage, Difficulty.hard);
        state.wave = miniBossWave - 1;
        state.phase = BrawlPhase.dialogue;
        advanceBrawl(state);
        final enemy = state.enemies.single;
        expect(enemy.kind, EnemyKind.miniBoss);
        expect(enemy.name, profile.name);
        expect(enemy.hp, (profile.hp * difficulties[Difficulty.hard]!.enemyHp).round());
        enemy.x = state.hero.x + 95;
        enemy.attackTimer = 0;
        stepBrawl(state, 1 / 60, const Controls());
        final cast = enemy.cast!;
        final charge = state.events.singleWhere((event) => event.type == BrawlEventType.charge);
        expect(cast.move, AbilityId.special1);
        expect(cast.windup, profile.skill.windup);
        expect(charge.zones, cast.zones);
        expect(charge.kind, EnemyKind.miniBoss);
        stepBrawl(state, cast.duration, const Controls(guard: true));
        final release = state.events.singleWhere((event) => event.type == BrawlEventType.attack);
        expect(release.zones, cast.zones);
        expect(release.kind, EnemyKind.miniBoss);

        enemy.x = state.hero.x + 95;
        enemy.attackTimer = 0;
        stepBrawl(state, 1 / 60, const Controls(guard: true));
        expect(enemy.attackKind, EnemyAttackKind.punch);
        expect(enemy.cast, isNull);
        expect(enemy.meleeCombo, isNull);
      }
    });

    test('spawns each Musim 2 crew and casts all four skills for its boss', () {
      const encounters = [
        ('Anak Segel', 'Raksa Segel', 'Kunci Halaman', KickStyle.front),
        ('Penjaga Gilingan', 'Rudi Giling', 'Pusaran Gilingan', KickStyle.spin),
        ('Kroco Dinamo', 'Jaka Dinamo', 'Balik Polaritas', KickStyle.high),
        ('Anak Tambat', 'Nurdin Arus', 'Pasang Sungai', KickStyle.front),
        ('Pengawal Rantai', 'Seno Rantai', 'Gudang Berdentum', KickStyle.front),
      ];
      expect(stages.length, firstSeasonStageCount + encounters.length);
      expect(bosses.length, stages.length);
      expect(bossSkills.length, stages.length);

      for (final (offset, encounter) in encounters.indexed) {
        final (crew, bossName, ultimateName, kickStyle) = encounter;
        final stage = firstSeasonStageCount + offset;
        expect(bossKickStyle(stage), kickStyle);
        expect(bossSkills[stage][AbilityId.ultimate]!.name, ultimateName);

        for (final move in abilityIds) {
          final state = createBrawl(FighterId.bima, stage);
          expect(state.enemies.first.name, crew);
          expect(state.enemies.first.hp, 64 + offset * 5);

          state.wave = miniBossWave;
          state.phase = BrawlPhase.dialogue;
          advanceBrawl(state);
          final boss = state.enemies.single;
          expect(boss.name, bossName);
          expect(boss.hp, 190 + offset * 17);
          boss.x = state.hero.x + 65;
          boss.attackTimer = 0;
          boss.attackCount = difficulties[Difficulty.normal]!.bossMoves
              .indexOf(move.asMove);

          stepBrawl(state, 1 / 60, const Controls());
          final cast = boss.cast!;
          expect(cast.move, move);
          expect(cast.released, isFalse);
          final charge = state.events.singleWhere((event) => event.type == BrawlEventType.charge);
          expect(charge.zones, cast.zones);
          stepBrawl(state, cast.windup + 1 / 60, const Controls());
          final release = state.events.singleWhere(
            (event) => event.type == BrawlEventType.attack &&
                event.source == EventSource.enemy,
          );
          expect(release.move, move.asMove);
          expect(release.zones, cast.zones);
        }
      }
    });

    test('uses the warned footprints and jump height to resolve Season 2 casts', () {
      const cases = [
        (firstSeasonStageCount, AbilityId.special1, 0.0, 0.0, false),
        (firstSeasonStageCount, AbilityId.special1, 1.65, 0.0, true),
        (firstSeasonStageCount + 1, AbilityId.special3, 0.0, 0.0, false),
        (firstSeasonStageCount + 1, AbilityId.special3, 0.75, 0.0, true),
        (firstSeasonStageCount, AbilityId.special2, 0.0, 23.0, true),
        (firstSeasonStageCount, AbilityId.special2, 0.0, 24.0, false),
      ];
      for (final (stage, move, offset, y, hit) in cases) {
        final state = createBrawl(FighterId.bima, stage)..wave = miniBossWave;
        state.phase = BrawlPhase.dialogue;
        advanceBrawl(state);
        final boss = state.enemies.single;
        state.hero.x = 400;
        boss.x = 470;
        boss.attackTimer = 0;
        boss.attackCount = difficulties[Difficulty.normal]!.bossMoves.indexOf(move.asMove);
        stepBrawl(state, 1 / 60, const Controls());
        final cast = boss.cast!;
        boss.actionTime = cast.duration - cast.windup + 0.005;
        state.hero.x = cast.center + cast.radius * offset;
        state.hero.y = y;
        stepBrawl(state, 1 / 60, const Controls());
        expect(state.hero.hp < state.hero.maxHp, hit, reason: 'stage $stage, $move, offset $offset, y $y');
      }
    });
  });
}
