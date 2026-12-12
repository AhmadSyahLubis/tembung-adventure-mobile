import 'package:flutter_test/flutter_test.dart';
import 'package:tembung_adventure_mobile/game/engine/abilities.dart';
import 'package:tembung_adventure_mobile/game/engine/animation_helpers.dart';
import 'package:tembung_adventure_mobile/game/engine/brawl.dart';
import 'package:tembung_adventure_mobile/game/engine/data.dart';
import 'package:tembung_adventure_mobile/game/engine/difficulty.dart';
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
        state.wave = 3;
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

    test('bocil flees on hit and drains meter on special attack', () {
      final state = createBrawl(FighterId.raka, 0);
      final bocil = state.enemies.firstWhere((e) => e.kind == EnemyKind.bocil);
      state.hero.meter = 40;
      bocil.x = state.hero.x + 50;
      bocil.attackTimer = 0;
      stepBrawl(state, 1 / 60, const Controls());
      expect(state.hero.meter, lessThan(40));

      stepBrawl(state, 1 / 60, const Controls(punch: true));
      stepBrawl(state, 0.12, const Controls());
      expect(bocil.fleeing, isTrue);
      expect(bocil.hp, 0);
    });

    test('progresses waves to boss victory and unlocks veryHard only after clear', () {
      expect(availableDifficulties(4, stages.length), hasLength(3));
      expect(availableDifficulties(5, stages.length), hasLength(4));

      final state = createBrawl(FighterId.raka, 0, Difficulty.easy);
      state.wave = 3;
      state.phase = BrawlPhase.dialogue;
      advanceBrawl(state);
      expect(state.wave, 4);
      expect(state.enemies.single.kind, EnemyKind.boss);
      expect(bossSkills[0][AbilityId.ultimate]!.name, 'Badai Tugu');

      final boss = state.enemies.single;
      boss.hp = 0;
      boss.downTime = 0.85;
      stepBrawl(state, 1 / 60, const Controls());
      expect(state.phase, BrawlPhase.victory);
    });
  });
}
