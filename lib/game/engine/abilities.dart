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

enum BossSkillShape { line, burst, target }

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
  {
    AbilityId.special1: BossSkill(
      name: 'Cap Batu',
      shape: BossSkillShape.line,
      reach: 155,
      damage: 11,
      effect: BossEffect.chip,
      power: 3,
      windup: 0.36,
    ),
    AbilityId.special2: BossSkill(
      name: 'Dorong Palet',
      shape: BossSkillShape.line,
      reach: 206,
      damage: 13,
      effect: BossEffect.push,
      power: 68,
      windup: 0.41,
    ),
    AbilityId.special3: BossSkill(
      name: 'Injak Lantai',
      shape: BossSkillShape.burst,
      reach: 145,
      damage: 13,
      effect: BossEffect.slow,
      power: 1.35,
      windup: 0.48,
    ),
    AbilityId.ultimate: BossSkill(
      name: 'Segel Tanah',
      shape: BossSkillShape.burst,
      reach: 185,
      damage: 26,
      effect: BossEffect.chip,
      power: 8,
      windup: 0.88,
    ),
  },
  {
    AbilityId.special1: BossSkill(
      name: 'Hembus Sekam',
      shape: BossSkillShape.line,
      reach: 190,
      damage: 10,
      effect: BossEffect.push,
      power: 60,
      windup: 0.34,
    ),
    AbilityId.special2: BossSkill(
      name: 'Sabet Cerobong',
      shape: BossSkillShape.burst,
      reach: 125,
      damage: 11,
      effect: BossEffect.stagger,
      power: 0.35,
      windup: 0.28,
    ),
    AbilityId.special3: BossSkill(
      name: 'Badai Gilingan',
      shape: BossSkillShape.line,
      reach: 272,
      damage: 11,
      effect: BossEffect.push,
      power: 98,
      windup: 0.45,
    ),
    AbilityId.ultimate: BossSkill(
      name: 'Puting Sekam',
      shape: BossSkillShape.burst,
      reach: 165,
      damage: 24,
      effect: BossEffect.push,
      power: 124,
      windup: 0.82,
    ),
  },
  {
    AbilityId.special1: BossSkill(
      name: 'Sengat Dinamo',
      shape: BossSkillShape.line,
      reach: 195,
      damage: 12,
      effect: BossEffect.drain,
      power: 24,
      windup: 0.29,
    ),
    AbilityId.special2: BossSkill(
      name: 'Percik Aki',
      shape: BossSkillShape.burst,
      reach: 122,
      damage: 13,
      effect: BossEffect.stagger,
      power: 0.44,
      windup: 0.35,
    ),
    AbilityId.special3: BossSkill(
      name: 'Sambar Garasi',
      shape: BossSkillShape.target,
      reach: 62,
      damage: 16,
      effect: BossEffect.drain,
      power: 13,
      windup: 0.5,
    ),
    AbilityId.ultimate: BossSkill(
      name: 'Lonjakan Arus',
      shape: BossSkillShape.target,
      reach: 108,
      damage: 26,
      effect: BossEffect.drain,
      power: 44,
      windup: 0.78,
    ),
  },
  {
    AbilityId.special1: BossSkill(
      name: 'Pusaran Tambat',
      shape: BossSkillShape.burst,
      reach: 156,
      damage: 12,
      effect: BossEffect.slow,
      power: 1.85,
      windup: 0.38,
    ),
    AbilityId.special2: BossSkill(
      name: 'Ombak Tongkang',
      shape: BossSkillShape.line,
      reach: 247,
      damage: 13,
      effect: BossEffect.push,
      power: 62,
      windup: 0.35,
    ),
    AbilityId.special3: BossSkill(
      name: 'Tarik Tambatan',
      shape: BossSkillShape.target,
      reach: 76,
      damage: 12,
      effect: BossEffect.pull,
      power: 92,
      windup: 0.49,
    ),
    AbilityId.ultimate: BossSkill(
      name: 'Gelombang Deli',
      shape: BossSkillShape.line,
      reach: 286,
      damage: 26,
      effect: BossEffect.slow,
      power: 2.85,
      windup: 0.85,
    ),
  },
  {
    AbilityId.special1: BossSkill(
      name: 'Dentum Rantai',
      shape: BossSkillShape.line,
      reach: 198,
      damage: 13,
      effect: BossEffect.echo,
      power: 1.15,
      windup: 0.32,
    ),
    AbilityId.special2: BossSkill(
      name: 'Guncang Gudang',
      shape: BossSkillShape.burst,
      reach: 128,
      damage: 15,
      effect: BossEffect.stagger,
      power: 0.52,
      windup: 0.28,
    ),
    AbilityId.special3: BossSkill(
      name: 'Sentak Rantai',
      shape: BossSkillShape.target,
      reach: 74,
      damage: 14,
      effect: BossEffect.pull,
      power: 100,
      windup: 0.46,
    ),
    AbilityId.ultimate: BossSkill(
      name: 'Gema Rantai',
      shape: BossSkillShape.target,
      reach: 128,
      damage: 28,
      effect: BossEffect.echo,
      power: 1.55,
      windup: 0.9,
    ),
  },
];
