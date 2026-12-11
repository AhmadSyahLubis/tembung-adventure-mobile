import 'dart:math' as math;
import 'abilities.dart';
import 'animation_helpers.dart';
import 'data.dart';
import 'difficulty.dart';
import 'melee_combo.dart';
import 'melee_motion.dart';
import 'types.dart';

const List<String> _minionNames = [
  'Anak Peluit',
  'Penjaga Kanal',
  'Kroco Kabel',
  'Penagih Pasar',
  'Pengikut Gema',
];

const double _BOSS_GUARD_TRIGGER_TIME = 0.64;
const double _HERO_BUFFER_WINDOW = 0.65;
const double _HERO_COMBO_WINDOW = 0.52;
const double _HERO_GRAVITY = 1250;

const List<MeleeCombo> _bossComboByStage = [
  MeleeCombo.push,
  MeleeCombo.sweep,
  MeleeCombo.stagger,
  MeleeCombo.push,
  MeleeCombo.sweep,
];

double _clamp(double value, double min, double max) =>
    math.max(min, math.min(max, value));

int _clampInt(int value, int min, int max) =>
    math.max(min, math.min(max, value));

int _sign(double value) => value < 0 ? -1 : 1;

void _spawnWave(BrawlState state, int wave) {
  final stage = state.stageIndex;
  final rules = difficulties[state.difficulty]!;
  state.wave = wave;
  if (wave == 4) {
    final hp = ((70 + stage * 12) * rules.enemyHp).round();
    state.enemies = [
      BrawlEnemy(
        id: wave * 10,
        kind: EnemyKind.boss,
        name: bosses[stage].name,
        x: 740,
        hp: hp,
        maxHp: hp,
        facing: -1,
        action: EnemyAction.idle,
        actionTime: 0,
        attackTimer: 1.3,
        attackCount: 2,
        attackKind: EnemyAttackKind.special,
        meleeSides: initialMeleeSides,
        strikeNumber: 0,
        nextComboAt: state.elapsed + 4,
        walkDistance: 0,
        downTime: 0,
        fleeing: false,
        hitFlash: 0,
      ),
    ];
  } else {
    final count = wave == 3 ? 4 : 3;
    state.enemies = List<BrawlEnemy>.generate(count, (index) {
      final kind = wave == 2
          ? (index == 1 ? EnemyKind.bocil : EnemyKind.preman)
          : (index == (wave == 3 ? 3 : 2)
              ? EnemyKind.bocil
              : EnemyKind.preman);
      final hp = kind == EnemyKind.bocil
          ? 1
          : ((24 + stage * 4 + wave * 2) * rules.enemyHp).round();
      return BrawlEnemy(
        id: wave * 10 + index,
        kind: kind,
        name: kind == EnemyKind.bocil ? 'Bocil Usil' : _minionNames[stage],
        x: 565 + index * 105.0,
        hp: hp,
        maxHp: hp,
        facing: -1,
        action: EnemyAction.idle,
        actionTime: 0,
        attackTimer: 1.3 + index * 0.45,
        attackCount: 0,
        attackKind: EnemyAttackKind.punch,
        meleeSides: initialMeleeSides,
        strikeNumber: 0,
        walkDistance: 0,
        downTime: 0,
        fleeing: false,
        hitFlash: 0,
      );
    });
  }
  state.events.add(BrawlEvent(
    type: BrawlEventType.wave,
    x: 480,
    source: EventSource.enemy,
  ));
}

BrawlState createBrawl(
  FighterId player,
  int stageIndex, [
  Difficulty difficulty = Difficulty.normal,
]) {
  final heroData = fighters[player]!;
  final state = BrawlState(
    hero: BrawlHero(
      id: player,
      x: 210,
      y: 0,
      vy: 0,
      hp: heroData.hp,
      maxHp: heroData.hp,
      meter: 0,
      facing: 1,
      action: Move.idle,
      actionTime: 0,
      meleeSides: initialMeleeSides,
      strikeNumber: 0,
      bufferedStrikes: [],
      cooldowns: [0, 0, 0],
      guarding: false,
      downTime: 0,
      hitFlash: 0,
      invulnerableTime: 0,
      slowTime: 0,
      pulseTime: 0,
      landingTime: 0,
      travelDistance: 0,
    ),
    enemies: [],
    difficulty: difficulty,
    stageIndex: _clampInt(stageIndex, 0, 4),
    wave: 1,
    phase: BrawlPhase.playing,
    events: [],
    elapsed: 0,
    combo: 0,
    score: 0,
  );
  _spawnWave(state, 1);
  return state;
}

void advanceBrawl(BrawlState state) {
  if (state.phase != BrawlPhase.dialogue || state.wave >= 4) return;
  state.events = [];
  clearMeleeInput(state.hero);
  state.hero.completedFinisher = null;
  _spawnWave(state, state.wave + 1);
  state.hero.hp = math.min(
    state.hero.maxHp,
    state.hero.hp + difficulties[state.difficulty]!.healBetweenWaves,
  );
  state.phase = BrawlPhase.playing;
}

void clearMeleeInput(BrawlHero hero) {
  hero.bufferedStrikes = [];
  hero.meleeHistory = null;
}

({List<MeleeMove> moves, MeleeCombo? completed}) heroComboPreview(
  BrawlState state,
) {
  final hero = state.hero;
  final elapsed = state.elapsed;
  final history = hero.meleeHistory;
  final melee = hero.action.asMeleeMove;
  final windup = melee != null &&
          isMeleeWindup(
              heroMelee(hero.id, melee, hero.meleeSides[melee]), hero.actionTime)
      ? melee
      : null;
  final recent = history != null && history.expiresAt >= elapsed
      ? history.moves
      : const <MeleeMove>[];
  final moves = windup != null && hero.finisher != null
      ? List<MeleeMove>.from(meleeCombos[hero.finisher!]!.moves)
      : List<MeleeMove>.from(recent);
  if (windup != null && hero.finisher == null) moves.add(windup);
  for (final strike in hero.bufferedStrikes) {
    if (strike.expiresAt >= elapsed) moves.add(strike.move);
  }
  final completed = hero.completedFinisher;
  return (
    moves: moves,
    completed:
        completed != null && completed.expiresAt >= elapsed ? completed.id : null,
  );
}

void _attack(BrawlState state, Move move) {
  final hero = state.hero;
  final data = fighters[hero.id]!;
  final abilityId = move.asAbilityId;
  final def = abilityId != null ? data.ability(abilityId) : null;
  final meleeMove = move.asMeleeMove;
  hero.finisher = null;
  if (meleeMove != null) {
    hero.meleeSides = alternateMeleeSide(hero.meleeSides, meleeMove);
    hero.strikeNumber++;
    final history = hero.meleeHistory;
    if (history != null && history.expiresAt >= state.elapsed) {
      hero.finisher = matchFinisher(history.moves, meleeMove);
    }
  } else {
    clearMeleeInput(hero);
  }
  final duration = meleeMove != null
      ? heroMelee(hero.id, meleeMove, hero.meleeSides[meleeMove]).duration
      : def!.duration;
  final range = (def?.range ?? (move == Move.kick ? 115 : 92)) +
      (hero.finisher != null ? meleeCombos[hero.finisher!]!.reach : 0);

  final activeEnemies = state.enemies
      .where((enemy) => enemy.hp > 0 && !enemy.fleeing)
      .toList()
    ..sort((a, b) =>
        (a.x - hero.x).abs().compareTo((b.x - hero.x).abs()));
  final nearest = activeEnemies.isNotEmpty ? activeEnemies.first : null;
  if (nearest != null &&
      (nearest.x - hero.x).abs() <= range + 40 &&
      nearest.x != hero.x) {
    hero.facing = _sign(nearest.x - hero.x);
  }
  hero.action = move;
  hero.actionTime = duration;
  hero.cast = null;
  if (abilityId != null) {
    hero.cast = AbilityCast(
      move: abilityId,
      duration: duration,
      windup: duration * (abilityId == AbilityId.ultimate ? 0.39 : 0.28),
      released: false,
    );
    if (abilityId == AbilityId.ultimate) {
      hero.meter = 0;
    } else {
      hero.cooldowns[abilityIds.indexOf(abilityId)] = def!.cooldown;
    }
  }
}

void _resolveHeroAttack(BrawlState state, Move move) {
  final hero = state.hero;
  final abilityId = move.asAbilityId;
  final def =
      abilityId != null ? fighters[hero.id]!.ability(abilityId) : null;
  final meleeMove = move.asMeleeMove;
  final finisher = meleeMove != null ? hero.finisher : null;
  if (finisher != null) {
    hero.completedFinisher =
        CompletedFinisher(id: finisher, expiresAt: state.elapsed + 1.25);
  }
  final combo = finisher != null ? meleeCombos[finisher] : null;
  final range = (def?.range ?? (move == Move.kick ? 115.0 : 92.0)) +
      (combo?.reach ?? 0);
  final damage =
      (def?.damage ?? (move == Move.kick ? 12 : 8)) + (combo?.damage ?? 0);
  final event = BrawlEvent(
    type: BrawlEventType.attack,
    x: hero.x,
    move: move,
    source: EventSource.hero,
    facing: hero.facing,
    radius: range,
    meleeSide: meleeMove != null ? hero.meleeSides[meleeMove] : null,
    kickStyle: move == Move.kick
        ? heroKickStyle(hero.id, hero.meleeSides.kick)
        : null,
    finisher: finisher,
  );
  state.events.add(event);

  if ((move == Move.special2 && hero.id == FighterId.raka) ||
      (move == Move.special3 && hero.id == FighterId.bima)) {
    hero.x = _clamp(
        hero.x + hero.facing * (hero.id == FighterId.raka ? 45 : 32), 70, 890);
    state.events.add(BrawlEvent(
      type: BrawlEventType.dash,
      x: hero.x,
      source: EventSource.hero,
      move: move,
    ));
  }
  if (move == Move.special2 && damage == 0) {
    if (hero.id == FighterId.sari) {
      hero.x = _clamp(hero.x + hero.facing * 115, 80, 880);
      hero.invulnerableTime = math.max(hero.invulnerableTime, 0.3);
      state.events.add(BrawlEvent(
        type: BrawlEventType.dash,
        x: hero.x,
        source: EventSource.hero,
        move: move,
      ));
    } else {
      hero.hp =
          _clampInt(hero.hp + (hero.id == FighterId.bima ? 7 : 5), 0, hero.maxHp);
      hero.invulnerableTime = math.max(
          hero.invulnerableTime, hero.id == FighterId.nala ? 0.85 : 0.45);
      state.events.add(BrawlEvent(
        type: BrawlEventType.shield,
        x: hero.x,
        source: EventSource.hero,
        move: move,
      ));
    }
  }
  if (damage == 0) return;

  final wind = hero.id == FighterId.fatih;
  final radial = move == Move.ultimate ||
      (move == Move.special3 &&
          (hero.id == FighterId.raka ||
              hero.id == FighterId.nala ||
              wind)) ||
      (wind && move == Move.special2);
  final candidates = state.enemies
      .where((enemy) =>
          enemy.hp > 0 &&
          !enemy.fleeing &&
          (enemy.x - hero.x).abs() <= range &&
          (radial || (enemy.x - hero.x) * hero.facing >= -25))
      .toList();
  final singleTarget = (meleeMove != null && !(combo?.sweep ?? false)) ||
      (move == Move.special3 && hero.id == FighterId.sari);
  final List<BrawlEnemy> targets;
  if (singleTarget) {
    candidates.sort((a, b) =>
        (a.x - hero.x).abs().compareTo((b.x - hero.x).abs()));
    targets = candidates.take(1).toList();
  } else {
    targets = candidates;
  }

  if (move == Move.special3 && hero.id == FighterId.sari) {
    event.x = targets.isNotEmpty
        ? targets.first.x
        : _clamp(hero.x + hero.facing * range * 0.6, 40, 920);
    event.radius = 74;
  }

  for (final enemy in targets) {
    if (enemy.kind == EnemyKind.bocil) {
      enemy.fleeing = true;
      enemy.action = EnemyAction.flee;
      enemy.actionTime = 0;
      enemy.facing = _sign(enemy.x - hero.x);
      enemy.walkDistance = 0;
      enemy.hp = 0;
      state.events.add(BrawlEvent(
        type: BrawlEventType.flee,
        x: enemy.x,
        source: EventSource.enemy,
        kind: EnemyKind.bocil,
      ));
      continue;
    }
    if (enemy.action == EnemyAction.guard &&
        enemy.actionTime > 0 &&
        move != Move.ultimate &&
        (hero.x - enemy.x) * enemy.facing >= 0) {
      if (def != null) {
        enemy.hp = math.max(1, enemy.hp - math.max(1, damage ~/ 4));
      }
      state.events.add(BrawlEvent(
        type: BrawlEventType.guard,
        x: enemy.x,
        source: EventSource.enemy,
        kind: EnemyKind.boss,
      ));
      continue;
    }
    enemy.hp = math.max(0, enemy.hp - damage);
    enemy.hitFlash = 0.17;
    if (enemy.hp == 0 || enemy.cast == null || move == Move.ultimate) {
      enemy.cast = null;
      enemy.meleeCombo = null;
      enemy.action = enemy.hp > 0 ? EnemyAction.hurt : EnemyAction.ko;
      enemy.actionTime = enemy.hp > 0
          ? (move == Move.special3 && hero.id == FighterId.sari
              ? 0.72
              : (combo?.stagger ?? 0.22))
          : 0;
    }
    if (enemy.hp > 0 && combo != null && combo.push > 0) {
      enemy.x = _clamp(enemy.x + hero.facing * combo.push, 40, 920);
    }
    final windPush = wind && move == Move.special1
        ? 35.0
        : wind && move == Move.special2
            ? 73.0
            : 0.0;
    if (enemy.hp > 0 && (move == Move.special3 || windPush > 0)) {
      final direction = _sign(enemy.x - hero.x);
      if (move == Move.special3 && (hero.id == FighterId.nala || wind)) {
        enemy.x -= direction *
            math.min(wind ? 92.0 : 64.0,
                math.max(0.0, (enemy.x - hero.x).abs() - 45.0));
      }
      final push = windPush > 0
          ? windPush
          : (hero.id == FighterId.raka
              ? 38.0
              : hero.id == FighterId.bima
                  ? 70.0
                  : 0.0);
      enemy.x = _clamp(enemy.x + direction * push, 40, 920);
    }
    if (enemy.hp == 0) {
      enemy.downTime = 0.001;
      state.score += enemy.kind == EnemyKind.boss ? 500 : 100;
      if (enemy.kind == EnemyKind.boss) hero.pulseTime = 0;
      state.events.add(BrawlEvent(
        type: BrawlEventType.ko,
        x: enemy.x,
        source: EventSource.enemy,
        kind: enemy.kind,
      ));
    } else {
      state.events.add(BrawlEvent(
        type: BrawlEventType.hit,
        x: enemy.x,
        source: EventSource.enemy,
        kind: enemy.kind,
      ));
    }
    if (move != Move.ultimate) {
      hero.meter =
          _clamp(hero.meter + (enemy.kind == EnemyKind.boss ? 9 : 12), 0, 100);
    }
    state.combo++;
  }
}

void _startBossCast(BrawlState state, BrawlEnemy boss, AbilityId move) {
  final skill = bossSkills[state.stageIndex][move]!;
  final radius =
      skill.shape == BossSkillShape.line ? skill.reach / 2 : skill.reach;
  final center = skill.shape == BossSkillShape.target
      ? state.hero.x
      : skill.shape == BossSkillShape.line
          ? boss.x + boss.facing * radius
          : boss.x;
  final duration = skill.windup + (move == AbilityId.ultimate ? 0.65 : 0.42);
  boss.cast = BossCast(
    move: move,
    center: center,
    radius: radius,
    windup: skill.windup,
    duration: duration,
    released: false,
  );
  boss.action = EnemyAction.attack;
  boss.actionTime = duration;
  boss.attackKind = EnemyAttackKind.special;
  state.events.add(BrawlEvent(
    type: BrawlEventType.charge,
    x: center,
    move: move.asMove,
    source: EventSource.enemy,
    kind: EnemyKind.boss,
    radius: radius,
  ));
}

void _startBossMelee(BrawlState state, BrawlEnemy boss, MeleeMove move) {
  boss.action = EnemyAction.attack;
  boss.attackKind =
      move == MeleeMove.punch ? EnemyAttackKind.punch : EnemyAttackKind.kick;
  boss.meleeSides = alternateMeleeSide(boss.meleeSides, move);
  boss.strikeNumber++;
  boss.actionTime =
      bossMelee(state.stageIndex, move, boss.meleeSides[move]).duration;
}

void _releaseBossCast(BrawlState state, BrawlEnemy boss, BossCast cast) {
  final hero = state.hero;
  final skill = bossSkills[state.stageIndex][cast.move]!;
  final damageScale = difficulties[state.difficulty]!.enemyDamage;
  cast.released = true;
  state.events.add(BrawlEvent(
    type: BrawlEventType.attack,
    x: cast.center,
    move: cast.move.asMove,
    source: EventSource.enemy,
    kind: EnemyKind.boss,
    attackKind: EnemyAttackKind.special,
    radius: cast.radius,
    facing: boss.facing,
  ));
  if ((hero.x - cast.center).abs() > cast.radius ||
      hero.y >= 52 ||
      hero.hp <= 0) {
    return;
  }
  final direction = _sign(hero.x - boss.x);
  if (hero.invulnerableTime == 0) {
    if (skill.effect == BossEffect.push) {
      hero.x = _clamp(hero.x + direction * skill.power, 70, 890);
    }
    if (skill.effect == BossEffect.pull) {
      hero.x -= direction *
          math.min(
              skill.power, math.max(0.0, (hero.x - boss.x).abs() - 35.0));
    }
    if (skill.effect == BossEffect.slow) {
      hero.slowTime = math.max(hero.slowTime, skill.power);
    }
    if (skill.effect == BossEffect.drain) {
      hero.meter = math.max(0.0, hero.meter - skill.power);
    }
    if (skill.effect == BossEffect.echo) {
      hero.pulseTime = skill.power;
    }
  }
  if (hero.guarding) {
    if (skill.effect == BossEffect.chip) {
      hero.hp =
          math.max(1, hero.hp - (skill.power * damageScale).round());
    }
    state.events.add(BrawlEvent(
      type: BrawlEventType.guard,
      x: hero.x,
      source: EventSource.hero,
    ));
  } else if (hero.invulnerableTime == 0) {
    clearMeleeInput(hero);
    hero.hp = math.max(0, hero.hp - (skill.damage * damageScale).round());
    hero.action = hero.hp > 0 ? Move.hurt : Move.ko;
    hero.cast = null;
    hero.actionTime = hero.hp > 0
        ? (skill.effect == BossEffect.stagger ? skill.power : 0.26)
        : 0;
    hero.hitFlash = 0.24;
    hero.invulnerableTime = 0.5;
    if (hero.hp == 0) hero.downTime = 0.001;
    state.events.add(BrawlEvent(
      type: hero.hp > 0 ? BrawlEventType.hit : BrawlEventType.ko,
      x: hero.x,
      source: EventSource.hero,
      kind: EnemyKind.boss,
    ));
  }
}

void stepBrawl(BrawlState state, double dt, Controls controls) {
  state.events = [];
  if (state.phase != BrawlPhase.playing) return;
  final hero = state.hero;
  final rules = difficulties[state.difficulty]!;
  state.elapsed += dt;
  for (int i = 0; i < hero.cooldowns.length; i++) {
    hero.cooldowns[i] = math.max(0, hero.cooldowns[i] - dt);
  }
  hero.hitFlash = math.max(0, hero.hitFlash - dt);
  hero.invulnerableTime = math.max(0, hero.invulnerableTime - dt);
  hero.landingTime = math.max(0, hero.landingTime - dt);
  hero.slowTime = math.max(0, hero.slowTime - dt);
  final pulseBefore = hero.pulseTime;
  hero.pulseTime = math.max(0, hero.pulseTime - dt);
  if (pulseBefore > 0.3 &&
      hero.pulseTime <= 0.3 &&
      !hero.guarding &&
      hero.invulnerableTime == 0) {
    clearMeleeInput(hero);
    hero.hp = math.max(0, hero.hp - (4 * rules.enemyDamage).round());
    hero.hitFlash = 0.2;
    hero.invulnerableTime = 0.4;
    state.events.add(BrawlEvent(
      type: hero.hp > 0 ? BrawlEventType.hit : BrawlEventType.ko,
      x: hero.x,
      source: EventSource.hero,
      kind: EnemyKind.boss,
    ));
  }
  final previousActionTime = hero.actionTime;
  hero.actionTime = math.max(0, hero.actionTime - dt);

  if (hero.hp <= 0) {
    clearMeleeInput(hero);
    hero.action = Move.ko;
    if (hero.y > 0) {
      hero.vy = math.min(0.0, hero.vy) - _HERO_GRAVITY * dt;
      hero.y = math.max(0.0, hero.y + hero.vy * dt);
      if (hero.y == 0) hero.vy = 0;
    }
    hero.downTime += dt;
    if (hero.downTime >= HERO_DEFEAT_TIME) state.phase = BrawlPhase.defeat;
    return;
  }

  final heroCast = hero.cast;
  if (heroCast != null &&
      hero.action == heroCast.move.asMove &&
      !heroCast.released &&
      hero.actionTime <= heroCast.duration - heroCast.windup) {
    heroCast.released = true;
    _resolveHeroAttack(state, heroCast.move.asMove);
  }

  final heroActionMelee = hero.action.asMeleeMove;
  final currentMelee = heroActionMelee != null
      ? heroMelee(hero.id, heroActionMelee, hero.meleeSides[heroActionMelee])
      : null;
  if (heroActionMelee != null &&
      currentMelee != null &&
      crossedImpact(currentMelee, previousActionTime, hero.actionTime)) {
    _resolveHeroAttack(state, hero.action);
    final previous = hero.meleeHistory;
    final last = previous != null && previous.expiresAt >= state.elapsed &&
            previous.moves.isNotEmpty
        ? <MeleeMove>[previous.moves.last]
        : <MeleeMove>[];
    hero.meleeHistory = hero.finisher != null
        ? null
        : MeleeHistory(
            moves: [...last, heroActionMelee],
            expiresAt: state.elapsed + _HERO_COMBO_WINDOW,
          );
  }

  if (controls.guard) {
    clearMeleeInput(hero);
  } else if (currentMelee != null || hero.actionTime == 0) {
    final List<MeleeMove> fresh = controls.melee.isNotEmpty
        ? controls.melee
        : controls.kick
            ? const [MeleeMove.kick]
            : controls.punch
                ? const [MeleeMove.punch]
                : const [];
    hero.bufferedStrikes = [
      ...hero.bufferedStrikes.where((s) => s.expiresAt >= state.elapsed),
      ...fresh.take(3).map((m) => BufferedStrike(
            move: m,
            expiresAt: state.elapsed + _HERO_BUFFER_WINDOW,
          )),
    ].take(3).toList();
  }

  if (hero.actionTime == 0 || !hero.action.isAbilityMove) hero.cast = null;
  hero.guarding = controls.guard && hero.y == 0 && hero.actionTime == 0;

  if (hero.y > 0 || hero.vy > 0) {
    hero.y = math.max(0.0, hero.y + hero.vy * dt);
    hero.vy -= _HERO_GRAVITY * dt;
    if (hero.y == 0) {
      hero.vy = 0;
      hero.landingTime = 0.16;
      state.events.add(BrawlEvent(
        type: BrawlEventType.land,
        x: hero.x,
        source: EventSource.hero,
      ));
    }
  }
  if (controls.jump && hero.y == 0 && hero.actionTime == 0) {
    hero.vy = 450;
    hero.y = 0.01;
    hero.action = Move.jump;
    state.events.add(BrawlEvent(
      type: BrawlEventType.jump,
      x: hero.x,
      source: EventSource.hero,
    ));
  }

  if (hero.actionTime == 0 && !hero.guarding) {
    Move? move;
    if (controls.ultimate && hero.meter >= 100) {
      move = Move.ultimate;
    } else if (controls.special1 && hero.cooldowns[0] == 0) {
      move = Move.special1;
    } else if (controls.special2 && hero.cooldowns[1] == 0) {
      move = Move.special2;
    } else if (controls.special3 && hero.cooldowns[2] == 0) {
      move = Move.special3;
    } else if (hero.bufferedStrikes.isNotEmpty) {
      move = hero.bufferedStrikes.first.move.asMove;
    }
    if (move != null && move.isMelee) {
      hero.bufferedStrikes = hero.bufferedStrikes.sublist(1);
    }
    if (move != null) {
      _attack(state, move);
    } else if (controls.crouch && hero.y == 0) {
      hero.action = Move.crouch;
    } else {
      final speed = fighters[hero.id]!.speed * (hero.slowTime > 0 ? 0.55 : 1);
      final previousX = hero.x;
      hero.x = _clamp(hero.x + controls.move * speed * dt, 70, 890);
      if (controls.move != 0 && hero.y == 0) {
        final previousStep = (hero.travelDistance / WALK_STEP_DISTANCE).floor();
        hero.travelDistance += (hero.x - previousX).abs();
        if ((hero.travelDistance / WALK_STEP_DISTANCE).floor() > previousStep) {
          state.events.add(BrawlEvent(
            type: BrawlEventType.step,
            x: hero.x,
            source: EventSource.hero,
          ));
        }
      }
      if (controls.move != 0) hero.facing = _sign(controls.move);
      hero.action = hero.y > 0
          ? Move.jump
          : hero.x != previousX
              ? Move.walk
              : Move.idle;
    }
  } else if (hero.guarding) {
    hero.action = Move.guard;
  } else if (!controls.guard &&
      currentMelee != null &&
      canLinkMelee(currentMelee, hero.actionTime) &&
      hero.bufferedStrikes.isNotEmpty) {
    final next = hero.bufferedStrikes.first;
    hero.bufferedStrikes = hero.bufferedStrikes.sublist(1);
    _attack(state, next.move.asMove);
  }

  for (final enemy in state.enemies) {
    enemy.hitFlash = math.max(0, enemy.hitFlash - dt);
    if (enemy.fleeing) {
      enemy.actionTime += dt;
      final runningTime = _clamp(enemy.actionTime - BOCIL_STARTLE_TIME, 0, dt);
      final previousX = enemy.x;
      enemy.x = _clamp(enemy.x + enemy.facing * 290 * runningTime, 0, 980);
      enemy.walkDistance += (enemy.x - previousX).abs();
      continue;
    }
    final previousEnemyActionTime = enemy.actionTime;
    enemy.actionTime = math.max(0, enemy.actionTime - dt);
    if (enemy.hp <= 0) {
      final previousDownTime = enemy.downTime;
      enemy.downTime += dt;
      enemy.action = EnemyAction.ko;
      enemy.cast = null;
      final landTime = ENEMY_LAND_TIME[enemy.kind];
      if (enemy.kind != EnemyKind.bocil &&
          landTime != null &&
          previousDownTime < landTime &&
          enemy.downTime >= landTime) {
        final landed =
            enemyFallPose(enemy.kind, enemy.downTime, enemy.x, enemy.facing);
        state.events.add(BrawlEvent(
          type: BrawlEventType.land,
          x: landed.x,
          source: EventSource.enemy,
          kind: enemy.kind,
        ));
      }
      continue;
    }
    final cast = enemy.cast;
    if (cast != null) {
      if (!cast.released &&
          enemy.actionTime <= cast.duration - cast.windup) {
        _releaseBossCast(state, enemy, cast);
      }
      if (enemy.actionTime > 0) continue;
      enemy.cast = null;
    }

    if (enemy.kind == EnemyKind.boss &&
        enemy.action == EnemyAction.attack &&
        (enemy.attackKind == EnemyAttackKind.punch ||
            enemy.attackKind == EnemyAttackKind.kick)) {
      final move = enemy.attackKind == EnemyAttackKind.punch
          ? MeleeMove.punch
          : MeleeMove.kick;
      final motion = bossMelee(state.stageIndex, move, enemy.meleeSides[move]);
      final sequence = enemy.meleeCombo;
      final finisher = sequence?.step == 2 ? sequence!.name : null;
      final reach = (hero.x - enemy.x) * enemy.facing;
      if (crossedImpact(motion, previousEnemyActionTime, enemy.actionTime)) {
        state.events.add(BrawlEvent(
          type: BrawlEventType.attack,
          x: enemy.x,
          source: EventSource.enemy,
          kind: EnemyKind.boss,
          attackKind: enemy.attackKind,
          move: move.asMove,
          facing: enemy.facing,
          meleeSide: enemy.meleeSides[move],
          finisher: finisher,
          kickStyle: move == MeleeMove.kick
              ? bossKickStyle(state.stageIndex, enemy.meleeSides.kick)
              : null,
        ));
        if (reach >= -12 &&
            reach <= 128 + (finisher != null ? meleeCombos[finisher]!.reach : 0)) {
          _resolveEnemyMelee(state, enemy);
        }
      }
      if (sequence != null &&
          sequence.step < 2 &&
          canLinkMelee(motion, enemy.actionTime)) {
        if (hero.hp > 0 && reach >= -12 && reach <= 128) {
          final nextStep = sequence.step == 0 ? 1 : 2;
          enemy.meleeCombo = BossCombo(name: sequence.name, step: nextStep);
          _startBossMelee(
              state, enemy, meleeCombos[sequence.name]!.moves[nextStep]);
          continue;
        }
        enemy.meleeCombo = null;
      }
    }

    if (enemy.actionTime > 0) continue;
    enemy.meleeCombo = null;
    final distance = (hero.x - enemy.x).abs();
    enemy.facing = _sign(hero.x - enemy.x);
    final previousAttackTimer = enemy.attackTimer;
    enemy.attackTimer -= dt;

    if (enemy.kind == EnemyKind.boss &&
        distance <= 128 &&
        enemy.attackCount % 4 == 0 &&
        previousAttackTimer > _BOSS_GUARD_TRIGGER_TIME &&
        enemy.attackTimer <= _BOSS_GUARD_TRIGGER_TIME) {
      enemy.action = EnemyAction.guard;
      enemy.actionTime = BOSS_GUARD_DURATION;
      continue;
    }

    if (enemy.kind == EnemyKind.bocil) {
      enemy.action = EnemyAction.walk;
      final previousX = enemy.x;
      enemy.x = _clamp(enemy.x + enemy.facing * 95 * dt, 40, 920);
      enemy.walkDistance += (enemy.x - previousX).abs();
      if (distance < 105 && enemy.attackTimer <= 0) {
        enemy.attackTimer = 3.5;
        enemy.action = EnemyAction.attack;
        enemy.actionTime = 0.38;
        enemy.attackKind = EnemyAttackKind.special;
        hero.meter = math.max(0.0, hero.meter - (9 + state.stageIndex * 2));
        state.events.add(BrawlEvent(
          type: BrawlEventType.attack,
          x: enemy.x,
          source: EventSource.enemy,
          kind: EnemyKind.bocil,
          attackKind: EnemyAttackKind.special,
        ));
      }
    } else if (distance > (enemy.kind == EnemyKind.boss ? 128 : 74)) {
      enemy.action = EnemyAction.walk;
      final previousX = enemy.x;
      enemy.x = _clamp(
          enemy.x +
              enemy.facing * (enemy.kind == EnemyKind.boss ? 76 : 105) * dt,
          40,
          920);
      enemy.walkDistance += (enemy.x - previousX).abs();
    } else {
      enemy.action = EnemyAction.idle;
      if (enemy.attackTimer <= 0) {
        enemy.attackTimer = enemy.kind == EnemyKind.boss
            ? (1.7 - state.stageIndex * 0.05) * rules.bossDelay
            : 2.5;
        final move = enemy.kind == EnemyKind.boss
            ? rules.bossMoves[enemy.attackCount % rules.bossMoves.length]
            : const [
                Move.punch,
                Move.kick,
                Move.special1,
              ][enemy.attackCount % 3];
        enemy.attackCount++;
        if (enemy.kind == EnemyKind.boss && move.isAbilityMove) {
          _startBossCast(state, enemy, move.asAbilityId!);
          continue;
        }
        enemy.action = EnemyAction.attack;
        enemy.attackKind = move == Move.punch
            ? EnemyAttackKind.punch
            : move == Move.kick
                ? EnemyAttackKind.kick
                : EnemyAttackKind.special;
        if (enemy.kind == EnemyKind.boss && move.isMelee) {
          final name = _bossComboByStage[state.stageIndex];
          final meleeMove = move.asMeleeMove!;
          if (meleeMove == meleeCombos[name]!.moves[0] &&
              state.elapsed >= (enemy.nextComboAt ?? double.infinity)) {
            enemy.meleeCombo = BossCombo(name: name, step: 0);
            enemy.nextComboAt = state.elapsed + 10 * rules.bossDelay;
          }
          _startBossMelee(state, enemy, meleeMove);
          continue;
        }
        enemy.actionTime = 0.42;
        state.events.add(BrawlEvent(
          type: BrawlEventType.attack,
          x: enemy.x,
          source: EventSource.enemy,
          kind: enemy.kind,
          attackKind: enemy.attackKind,
        ));
        if (enemy.attackKind == EnemyAttackKind.special) {
          if (state.stageIndex == 0) {
            hero.x = _clamp(hero.x + enemy.facing * 24, 70, 890);
          }
          if (state.stageIndex == 1) hero.slowTime = 0.7;
          if (state.stageIndex == 2) hero.meter = math.max(0.0, hero.meter - 8);
          if (state.stageIndex == 3 && hero.guarding) {
            hero.hp = math.max(1, hero.hp - 1);
          }
          if (state.stageIndex == 4) hero.pulseTime = 0.55;
        }
        _resolveEnemyMelee(state, enemy);
      }
    }
  }

  if (state.enemies.every((e) => e.hp <= 0) &&
      state.enemies.every((e) =>
          e.fleeing ? e.actionTime >= 0.8 : e.downTime >= 0.85)) {
    state.phase =
        state.wave == 4 ? BrawlPhase.victory : BrawlPhase.dialogue;
  }
}

void _resolveEnemyMelee(BrawlState state, BrawlEnemy enemy) {
  final hero = state.hero;
  if (hero.hp <= 0) return;
  if (hero.guarding) {
    state.events.add(BrawlEvent(
      type: BrawlEventType.guard,
      x: hero.x,
      source: EventSource.hero,
    ));
    return;
  }
  if (hero.y >= 40 || hero.invulnerableTime > 0) return;

  final sequence = enemy.meleeCombo;
  final finisher =
      sequence?.step == 2 ? meleeCombos[sequence!.name] : null;
  final damage = enemy.kind == EnemyKind.boss
      ? 7 + state.stageIndex
      : enemy.attackKind == EnemyAttackKind.kick
          ? 5
          : 4;
  final strength = finisher != null
      ? 1.15
      : sequence != null
          ? 0.62
          : 1.0;
  hero.hp = math.max(
      0,
      hero.hp -
          (damage * strength * difficulties[state.difficulty]!.enemyDamage)
              .round());
  clearMeleeInput(hero);
  hero.hitFlash = 0.24;
  hero.invulnerableTime = sequence != null && finisher == null ? 0.15 : 0.5;
  hero.action = hero.hp > 0 ? Move.hurt : Move.ko;
  hero.cast = null;
  hero.actionTime = hero.hp > 0
      ? (finisher?.stagger ?? (sequence != null ? 0.11 : 0.22))
      : 0;
  if (hero.hp > 0 && finisher != null && finisher.push > 0) {
    hero.x = _clamp(hero.x + enemy.facing * finisher.push, 70, 890);
  }
  if (hero.hp == 0) hero.downTime = 0.001;
  state.events.add(BrawlEvent(
    type: hero.hp > 0 ? BrawlEventType.hit : BrawlEventType.ko,
    x: hero.x,
    source: EventSource.hero,
  ));
}
