import 'data.dart';
import 'types.dart';

class DifficultyConfig {
  final String name;
  final String label;
  final double enemyHp;
  final double enemyDamage;
  final int healBetweenWaves;
  final double bossDelay;
  final List<Move> bossMoves;

  const DifficultyConfig({
    required this.name,
    required this.label,
    required this.enemyHp,
    required this.enemyDamage,
    required this.healBetweenWaves,
    required this.bossDelay,
    required this.bossMoves,
  });
}

const List<Difficulty> difficultyOrder = [
  Difficulty.easy,
  Difficulty.normal,
  Difficulty.hard,
  Difficulty.veryHard,
];

const Map<Difficulty, DifficultyConfig> difficulties = {
  Difficulty.easy: DifficultyConfig(
    name: 'Pecundang',
    label: 'Mudah',
    enemyHp: 0.72,
    enemyDamage: 0.7,
    healBetweenWaves: 24,
    bossDelay: 1.25,
    bossMoves: [
      Move.special1,
      Move.kick,
      Move.punch,
      Move.kick,
      Move.special2,
      Move.punch,
      Move.kick,
      Move.special3,
      Move.punch,
      Move.ultimate,
    ],
  ),
  Difficulty.normal: DifficultyConfig(
    name: 'Jagoan',
    label: 'Normal',
    enemyHp: 1.0,
    enemyDamage: 1.0,
    healBetweenWaves: 18,
    bossDelay: 1.0,
    bossMoves: [
      Move.punch,
      Move.kick,
      Move.special1,
      Move.punch,
      Move.special2,
      Move.kick,
      Move.special3,
      Move.ultimate,
    ],
  ),
  Difficulty.hard: DifficultyConfig(
    name: 'Pentolan',
    label: 'Sulit',
    enemyHp: 1.5,
    enemyDamage: 1.25,
    healBetweenWaves: 12,
    bossDelay: 0.79,
    bossMoves: [
      Move.punch,
      Move.ultimate,
      Move.special1,
      Move.kick,
      Move.special2,
      Move.special3,
    ],
  ),
  Difficulty.veryHard: DifficultyConfig(
    name: 'Abang Abangan Koncet',
    label: 'Sangat sulit',
    enemyHp: 1.85,
    enemyDamage: 1.5,
    healBetweenWaves: 8,
    bossDelay: 0.62,
    bossMoves: [
      Move.special3,
      Move.ultimate,
      Move.special1,
      Move.kick,
      Move.special2,
      Move.punch,
    ],
  ),
};

List<Difficulty> availableDifficulties(int clearedStages) {
  return clearedStages >= firstSeasonStageCount
      ? difficultyOrder
      : difficultyOrder.sublist(0, 3);
}
