import 'data.dart';
import 'encounters.dart';
import 'types.dart';

const List<AbilityId> abilityIds = [
  AbilityId.special1,
  AbilityId.special2,
  AbilityId.special3,
  AbilityId.ultimate,
];

const double ABILITY_ART_HEIGHT = 362;

int abilityFrame(AbilityCast cast, double remaining) {
  final elapsed = cast.duration - remaining;
  final row = !cast.released
      ? 0
      : elapsed < cast.windup + (cast.duration - cast.windup) * 0.53
          ? 1
          : 2;
  return row * 4 + abilityIds.indexOf(cast.move);
}

enum BossEffect { push, pull, slow, drain, chip, echo, stagger }

enum BossSkillShape { line, burst, target, ring, pair, ground }

class BossSkill {
  final String name;
  final BossSkillShape shape;
  final double reach;
  final int damage;
  final BossEffect effect;
  final double power;
  final double windup;

  const BossSkill({
    required this.name,
    required this.shape,
    required this.reach,
    required this.damage,
    required this.effect,
    required this.power,
    required this.windup,
  });
}

const List<Map<AbilityId, BossSkill>> bossSkills = [
  {
    AbilityId.special1: BossSkill(
      name: 'Tiupan Peluit',
      shape: BossSkillShape.line,
      reach: 172,
      damage: 7,
      effect: BossEffect.push,
      power: 52,
      windup: 0.34,
    ),
    AbilityId.special2: BossSkill(
      name: 'Sabet Angin',
      shape: BossSkillShape.burst,
      reach: 115,
      damage: 9,
      effect: BossEffect.stagger,
      power: 0.32,
      windup: 0.28,
    ),
    AbilityId.special3: BossSkill(
      name: 'Hembus Simpang',
      shape: BossSkillShape.line,
      reach: 262,
      damage: 8,
      effect: BossEffect.push,
      power: 90,
      windup: 0.45,
    ),
    AbilityId.ultimate: BossSkill(
      name: 'Badai Tugu',
      shape: BossSkillShape.burst,
      reach: 156,
      damage: 19,
      effect: BossEffect.push,
      power: 116,
      windup: 0.82,
    ),
  },
  {
    AbilityId.special1: BossSkill(
      name: 'Pusaran Kanal',
      shape: BossSkillShape.burst,
      reach: 145,
      damage: 8,
      effect: BossEffect.slow,
      power: 1.7,
      windup: 0.38,
    ),
    AbilityId.special2: BossSkill(
      name: 'Ombak Jembatan',
      shape: BossSkillShape.line,
      reach: 233,
      damage: 10,
      effect: BossEffect.push,
      power: 55,
      windup: 0.35,
    ),
    AbilityId.special3: BossSkill(
      name: 'Tarikan Arus',
      shape: BossSkillShape.target,
      reach: 68,
      damage: 8,
      effect: BossEffect.pull,
      power: 84,
      windup: 0.49,
    ),
    AbilityId.ultimate: BossSkill(
      name: 'Banjir Lau Dendang',
      shape: BossSkillShape.line,
      reach: 274,
      damage: 20,
      effect: BossEffect.slow,
      power: 2.7,
      windup: 0.85,
    ),
  },
  {
    AbilityId.special1: BossSkill(
      name: 'Sengat Kabel',
      shape: BossSkillShape.line,
      reach: 181,
      damage: 9,
      effect: BossEffect.drain,
      power: 22,
      windup: 0.29,
    ),
    AbilityId.special2: BossSkill(
      name: 'Korslet',
      shape: BossSkillShape.burst,
      reach: 112,
      damage: 11,
      effect: BossEffect.stagger,
      power: 0.42,
      windup: 0.35,
    ),
    AbilityId.special3: BossSkill(
      name: 'Petir Tiang',
      shape: BossSkillShape.target,
      reach: 54,
      damage: 15,
      effect: BossEffect.drain,
      power: 11,
      windup: 0.5,
    ),
    AbilityId.ultimate: BossSkill(
      name: 'Padam Total',
      shape: BossSkillShape.target,
      reach: 99,
      damage: 24,
      effect: BossEffect.drain,
      power: 42,
      windup: 0.78,
    ),
  },
  {
    AbilityId.special1: BossSkill(
      name: 'Hantam Peti',
      shape: BossSkillShape.line,
      reach: 145,
      damage: 10,
      effect: BossEffect.chip,
      power: 3,
      windup: 0.36,
    ),
    AbilityId.special2: BossSkill(
      name: 'Sikut Lapak',
      shape: BossSkillShape.line,
      reach: 200,
      damage: 12,
      effect: BossEffect.push,
      power: 62,
      windup: 0.41,
    ),
    AbilityId.special3: BossSkill(
      name: 'Injak Papan',
      shape: BossSkillShape.burst,
      reach: 135,
      damage: 12,
      effect: BossEffect.slow,
      power: 1.25,
      windup: 0.48,
    ),
    AbilityId.ultimate: BossSkill(
      name: 'Runtuh Pajak',
      shape: BossSkillShape.burst,
      reach: 177,
      damage: 25,
      effect: BossEffect.chip,
      power: 7,
      windup: 0.88,
    ),
  },
  {
    AbilityId.special1: BossSkill(
      name: 'Gelombang Gema',
      shape: BossSkillShape.line,
      reach: 185,
      damage: 10,
      effect: BossEffect.echo,
      power: 1.05,
      windup: 0.32,
    ),
    AbilityId.special2: BossSkill(
      name: 'Dentum Dekat',
      shape: BossSkillShape.burst,
      reach: 119,
      damage: 13,
      effect: BossEffect.stagger,
      power: 0.48,
      windup: 0.28,
    ),
    AbilityId.special3: BossSkill(
      name: 'Umpan Balik',
      shape: BossSkillShape.target,
      reach: 67,
      damage: 12,
      effect: BossEffect.pull,
      power: 92,
      windup: 0.46,
    ),
    AbilityId.ultimate: BossSkill(
      name: 'Gema Pecah',
      shape: BossSkillShape.target,
      reach: 118,
      damage: 25,
      effect: BossEffect.echo,
      power: 1.45,
      windup: 0.9,
    ),
  },
  ...seasonTwoBossSkills,
];

BossSkill bossSkillFor(int stage, EnemyKind kind, AbilityId move) =>
    kind == EnemyKind.miniBoss
        ? miniBosses[stage].skill
        : bossSkills[stage][move]!;

bool usesEncounterEffect(int stage, EnemyKind? kind) =>
    kind == EnemyKind.miniBoss ||
    (kind == EnemyKind.boss && stage >= firstSeasonStageCount);

List<BossZone> bossSkillZones(
  BossSkillShape shape,
  double center,
  double radius,
) {
  switch (shape) {
    case BossSkillShape.ring:
      final inner = radius * 0.48;
      return List.unmodifiable([
        BossZone(center - radius, center - inner),
        BossZone(center + inner, center + radius),
      ]);
    case BossSkillShape.pair:
      final offset = radius * 1.65;
      return List.unmodifiable([
        BossZone(center - offset - radius, center - offset + radius),
        BossZone(center + offset - radius, center + offset + radius),
      ]);
    default:
      return List.unmodifiable([BossZone(center - radius, center + radius)]);
  }
}
