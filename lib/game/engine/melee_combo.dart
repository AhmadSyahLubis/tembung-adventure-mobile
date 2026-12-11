import 'dart:math' as math;
import 'types.dart';

class ComboDefinition {
  final String name;
  final String keys;
  final List<MeleeMove> moves;
  final int damage;
  final double reach;
  final double stagger;
  final double push;
  final bool sweep;

  const ComboDefinition({
    required this.name,
    required this.keys,
    required this.moves,
    required this.damage,
    required this.reach,
    required this.stagger,
    required this.push,
    required this.sweep,
  });
}

const Map<MeleeCombo, ComboDefinition> meleeCombos = {
  MeleeCombo.push: ComboDefinition(
    name: 'Tendang Dorong',
    keys: 'J J K',
    moves: [MeleeMove.punch, MeleeMove.punch, MeleeMove.kick],
    damage: 5,
    reach: 12,
    stagger: 0.32,
    push: 38,
    sweep: false,
  ),
  MeleeCombo.stagger: ComboDefinition(
    name: 'Tinju Susulan',
    keys: 'J K J',
    moves: [MeleeMove.punch, MeleeMove.kick, MeleeMove.punch],
    damage: 6,
    reach: 13,
    stagger: 0.42,
    push: 0,
    sweep: false,
  ),
  MeleeCombo.sweep: ComboDefinition(
    name: 'Sapu Balik',
    keys: 'K J K',
    moves: [MeleeMove.kick, MeleeMove.punch, MeleeMove.kick],
    damage: 3,
    reach: 10,
    stagger: 0.28,
    push: 14,
    sweep: true,
  ),
};

const List<MeleeCombo> comboOrder = [
  MeleeCombo.push,
  MeleeCombo.stagger,
  MeleeCombo.sweep,
];

MeleeCombo? matchFinisher(List<MeleeMove> previous, MeleeMove move) {
  if (previous.length < 2) return null;
  for (final id in comboOrder) {
    final moves = meleeCombos[id]!.moves;
    if (previous[0] == moves[0] &&
        previous[1] == moves[1] &&
        move == moves[2]) {
      return id;
    }
  }
  return null;
}

int comboPrefixLength(List<MeleeMove> recent, List<MeleeMove> pattern) {
  final maxCount = math.min(recent.length, pattern.length);
  for (int count = maxCount; count > 0; count--) {
    final start = recent.length - count;
    bool matches = true;
    for (int i = 0; i < count; i++) {
      if (recent[start + i] != pattern[i]) {
        matches = false;
        break;
      }
    }
    if (matches) return count;
  }
  return 0;
}
