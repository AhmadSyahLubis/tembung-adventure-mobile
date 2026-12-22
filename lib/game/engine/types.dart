enum FighterId { raka, nala, bima, sari, fatih }

enum Move {
  idle,
  walk,
  jump,
  crouch,
  guard,
  punch,
  kick,
  special1,
  special2,
  special3,
  ultimate,
  hurt,
  ko,
}

enum AbilityId { special1, special2, special3, ultimate }

enum MeleeMove { punch, kick }

enum KickStyle { front, high, spin }

enum MeleeSide { lead, rear }

enum MeleeCombo { push, stagger, sweep }

enum Difficulty { easy, normal, hard, veryHard }

enum EnemyKind { preman, bocil, miniBoss, boss }

extension EnemyKindHelpers on EnemyKind {
  bool get isBoss => this == EnemyKind.boss || this == EnemyKind.miniBoss;
}

enum EnemyAttackKind { punch, kick, special }

enum EnemyAction { idle, walk, attack, guard, hurt, ko, flee }

enum BrawlPhase { playing, dialogue, victory, defeat }

enum BrawlEventType {
  attack,
  charge,
  hit,
  guard,
  jump,
  land,
  step,
  ko,
  shield,
  dash,
  wave,
  flee,
}

enum EventSource { hero, enemy }

enum FighterElement { fire, water, lightning, earth, wind, echo }

class Controls {
  final double move;
  final bool jump;
  final bool crouch;
  final bool guard;
  final bool punch;
  final bool kick;
  final List<MeleeMove> melee;
  final bool special1;
  final bool special2;
  final bool special3;
  final bool ultimate;

  const Controls({
    this.move = 0,
    this.jump = false,
    this.crouch = false,
    this.guard = false,
    this.punch = false,
    this.kick = false,
    this.melee = const [],
    this.special1 = false,
    this.special2 = false,
    this.special3 = false,
    this.ultimate = false,
  });
}

class BrawlEvent {
  final BrawlEventType type;
  double x;
  final Move? move;
  final EventSource source;
  final EnemyKind? kind;
  final EnemyAttackKind? attackKind;
  final KickStyle? kickStyle;
  final MeleeSide? meleeSide;
  final MeleeCombo? finisher;
  final int? facing;
  double? radius;
  final List<BossZone> zones;

  BrawlEvent({
    required this.type,
    required this.x,
    required this.source,
    this.move,
    this.kind,
    this.attackKind,
    this.kickStyle,
    this.meleeSide,
    this.finisher,
    this.facing,
    this.radius,
    this.zones = const [],
  });

  BrawlEvent clone() => BrawlEvent(
        type: type,
        x: x,
        source: source,
        move: move,
        kind: kind,
        attackKind: attackKind,
        kickStyle: kickStyle,
        meleeSide: meleeSide,
        finisher: finisher,
        facing: facing,
        radius: radius,
        zones: zones,
      );
}

class BufferedStrike {
  final MeleeMove move;
  final double expiresAt;

  const BufferedStrike({required this.move, required this.expiresAt});

  BufferedStrike clone() => BufferedStrike(move: move, expiresAt: expiresAt);
}

class MeleeHistory {
  final List<MeleeMove> moves;
  final double expiresAt;

  const MeleeHistory({required this.moves, required this.expiresAt});

  MeleeHistory clone() =>
      MeleeHistory(moves: List<MeleeMove>.from(moves), expiresAt: expiresAt);
}

class AbilityCast {
  final AbilityId move;
  final double duration;
  final double windup;
  bool released;

  AbilityCast({
    required this.move,
    required this.duration,
    required this.windup,
    this.released = false,
  });

  AbilityCast clone() => AbilityCast(
        move: move,
        duration: duration,
        windup: windup,
        released: released,
      );
}

class BossZone {
  final double start;
  final double end;

  const BossZone(this.start, this.end);

  bool contains(double x) => x >= start && x <= end;
}

class BossCast extends AbilityCast {
  final double center;
  final double radius;
  final List<BossZone> zones;

  BossCast({
    required super.move,
    required super.duration,
    required super.windup,
    super.released = false,
    required this.center,
    required this.radius,
    required this.zones,
  });

  @override
  BossCast clone() => BossCast(
        move: move,
        duration: duration,
        windup: windup,
        released: released,
        center: center,
        radius: radius,
        zones: zones,
      );
}

class BossCombo {
  final MeleeCombo name;
  final int step;

  const BossCombo({required this.name, required this.step});

  BossCombo clone() => BossCombo(name: name, step: step);
}

class MeleeSides {
  final MeleeSide punch;
  final MeleeSide kick;

  const MeleeSides({required this.punch, required this.kick});

  MeleeSide operator [](MeleeMove move) =>
      move == MeleeMove.punch ? punch : kick;

  MeleeSides toggled(MeleeMove move) {
    if (move == MeleeMove.punch) {
      return MeleeSides(
        punch: punch == MeleeSide.lead ? MeleeSide.rear : MeleeSide.lead,
        kick: kick,
      );
    }
    return MeleeSides(
      punch: punch,
      kick: kick == MeleeSide.lead ? MeleeSide.rear : MeleeSide.lead,
    );
  }

  MeleeSides clone() => MeleeSides(punch: punch, kick: kick);
}

class BrawlHero {
  final FighterId id;
  double x;
  double y;
  double vy;
  int hp;
  final int maxHp;
  double meter;
  int facing;
  Move action;
  double actionTime;
  MeleeSides meleeSides;
  int strikeNumber;
  List<BufferedStrike> bufferedStrikes;
  MeleeHistory? meleeHistory;
  MeleeCombo? finisher;
  List<double> cooldowns;
  AbilityCast? cast;
  bool guarding;
  double downTime;
  double hitFlash;
  double invulnerableTime;
  double slowTime;
  double pulseTime;
  double landingTime;
  double travelDistance;
  double crouchProgress;

  BrawlHero({
    required this.id,
    required this.x,
    required this.y,
    required this.vy,
    required this.hp,
    required this.maxHp,
    required this.meter,
    required this.facing,
    required this.action,
    required this.actionTime,
    required this.meleeSides,
    required this.strikeNumber,
    required this.bufferedStrikes,
    this.meleeHistory,
    this.finisher,
    required this.cooldowns,
    this.cast,
    required this.guarding,
    required this.downTime,
    required this.hitFlash,
    required this.invulnerableTime,
    required this.slowTime,
    required this.pulseTime,
    required this.landingTime,
    required this.travelDistance,
    this.crouchProgress = 0,
  });

  BrawlHero clone() => BrawlHero(
        id: id,
        x: x,
        y: y,
        vy: vy,
        hp: hp,
        maxHp: maxHp,
        meter: meter,
        facing: facing,
        action: action,
        actionTime: actionTime,
        meleeSides: meleeSides.clone(),
        strikeNumber: strikeNumber,
        bufferedStrikes: bufferedStrikes.map((s) => s.clone()).toList(),
        meleeHistory: meleeHistory?.clone(),
        finisher: finisher,
        cooldowns: List<double>.from(cooldowns),
        cast: cast?.clone(),
        guarding: guarding,
        downTime: downTime,
        hitFlash: hitFlash,
        invulnerableTime: invulnerableTime,
        slowTime: slowTime,
        pulseTime: pulseTime,
        landingTime: landingTime,
        travelDistance: travelDistance,
        crouchProgress: crouchProgress,
      );
}

class BrawlEnemy {
  final int id;
  final EnemyKind kind;
  final String name;
  double x;
  int hp;
  final int maxHp;
  int facing;
  EnemyAction action;
  double actionTime;
  double attackTimer;
  int attackCount;
  EnemyAttackKind attackKind;
  MeleeSides meleeSides;
  int strikeNumber;
  BossCombo? meleeCombo;
  double? nextComboAt;
  BossCast? cast;
  double walkDistance;
  double downTime;
  bool fleeing;
  double hitFlash;

  BrawlEnemy({
    required this.id,
    required this.kind,
    required this.name,
    required this.x,
    required this.hp,
    required this.maxHp,
    required this.facing,
    required this.action,
    required this.actionTime,
    required this.attackTimer,
    required this.attackCount,
    required this.attackKind,
    required this.meleeSides,
    required this.strikeNumber,
    this.meleeCombo,
    this.nextComboAt,
    this.cast,
    required this.walkDistance,
    required this.downTime,
    required this.fleeing,
    required this.hitFlash,
  });

  BrawlEnemy clone() => BrawlEnemy(
        id: id,
        kind: kind,
        name: name,
        x: x,
        hp: hp,
        maxHp: maxHp,
        facing: facing,
        action: action,
        actionTime: actionTime,
        attackTimer: attackTimer,
        attackCount: attackCount,
        attackKind: attackKind,
        meleeSides: meleeSides.clone(),
        strikeNumber: strikeNumber,
        meleeCombo: meleeCombo?.clone(),
        nextComboAt: nextComboAt,
        cast: cast?.clone(),
        walkDistance: walkDistance,
        downTime: downTime,
        fleeing: fleeing,
        hitFlash: hitFlash,
      );
}

class BrawlState {
  BrawlHero hero;
  List<BrawlEnemy> enemies;
  final Difficulty difficulty;
  final int stageIndex;
  int wave;
  BrawlPhase phase;
  List<BrawlEvent> events;
  double elapsed;
  int combo;
  int score;

  BrawlState({
    required this.hero,
    required this.enemies,
    required this.difficulty,
    required this.stageIndex,
    required this.wave,
    required this.phase,
    required this.events,
    required this.elapsed,
    required this.combo,
    required this.score,
  });

  BrawlState clone() => BrawlState(
        hero: hero.clone(),
        enemies: enemies.map((e) => e.clone()).toList(),
        difficulty: difficulty,
        stageIndex: stageIndex,
        wave: wave,
        phase: phase,
        events: events.map((e) => e.clone()).toList(),
        elapsed: elapsed,
        combo: combo,
        score: score,
      );
}

extension MoveHelpers on Move {
  bool get isAbilityMove =>
      this == Move.special1 ||
      this == Move.special2 ||
      this == Move.special3 ||
      this == Move.ultimate;

  AbilityId? get asAbilityId {
    switch (this) {
      case Move.special1:
        return AbilityId.special1;
      case Move.special2:
        return AbilityId.special2;
      case Move.special3:
        return AbilityId.special3;
      case Move.ultimate:
        return AbilityId.ultimate;
      default:
        return null;
    }
  }

  bool get isMelee => this == Move.punch || this == Move.kick;

  MeleeMove? get asMeleeMove {
    switch (this) {
      case Move.punch:
        return MeleeMove.punch;
      case Move.kick:
        return MeleeMove.kick;
      default:
        return null;
    }
  }
}

extension AbilityMoveMapping on AbilityId {
  Move get asMove {
    switch (this) {
      case AbilityId.special1:
        return Move.special1;
      case AbilityId.special2:
        return Move.special2;
      case AbilityId.special3:
        return Move.special3;
      case AbilityId.ultimate:
        return Move.ultimate;
    }
  }
}

extension MeleeMoveMapping on MeleeMove {
  Move get asMove => this == MeleeMove.punch ? Move.punch : Move.kick;
}
