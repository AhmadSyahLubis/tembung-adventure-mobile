import 'dart:math' as math;
import 'abilities.dart';
import 'data.dart';
import 'types.dart';

const double EFFECT_CELL_SIZE = 384;
const double EFFECT_BASELINE = 344;

class _Placement {
  final double height;
  final bool grounded;
  final bool forward;
  final double? minWidth;

  const _Placement({
    required this.height,
    this.grounded = false,
    this.forward = false,
    this.minWidth,
  });
}

const Map<FighterId, Map<AbilityId, _Placement>> _heroPlacement = {
  FighterId.raka: {
    AbilityId.special1: _Placement(height: 118, forward: true, minWidth: 118),
    AbilityId.special2:
        _Placement(height: 106, forward: true, grounded: true, minWidth: 164),
    AbilityId.special3:
        _Placement(height: 200, grounded: true, minWidth: 172),
    AbilityId.ultimate: _Placement(height: 205, grounded: true),
  },
  FighterId.sari: {
    AbilityId.special1: _Placement(height: 104, forward: true),
    AbilityId.special2: _Placement(height: 138, forward: true, minWidth: 175),
    AbilityId.special3:
        _Placement(height: 253, grounded: true, minWidth: 104),
    AbilityId.ultimate: _Placement(height: 211, grounded: true),
  },
  FighterId.bima: {
    AbilityId.special1:
        _Placement(height: 120, forward: true, grounded: true),
    AbilityId.special2: _Placement(height: 183, minWidth: 156),
    AbilityId.special3:
        _Placement(height: 134, forward: true, grounded: true, minWidth: 166),
    AbilityId.ultimate: _Placement(height: 235, grounded: true),
  },
  FighterId.nala: {
    AbilityId.special1:
        _Placement(height: 165, forward: true, grounded: true),
    AbilityId.special2: _Placement(height: 190, minWidth: 150),
    AbilityId.special3: _Placement(height: 143, grounded: true),
    AbilityId.ultimate: _Placement(height: 214, grounded: true),
  },
  FighterId.fatih: {
    AbilityId.special1: _Placement(height: 114, forward: true),
    AbilityId.special2:
        _Placement(height: 145, grounded: true, minWidth: 225),
    AbilityId.special3:
        _Placement(height: 177, grounded: true, minWidth: 285),
    AbilityId.ultimate: _Placement(height: 266, grounded: true),
  },
};

const Map<FighterElement, List<_Placement>> _bossPlacement = {
  FighterElement.wind: [
    _Placement(height: 128),
    _Placement(height: 151),
    _Placement(height: 105),
    _Placement(height: 245, grounded: true),
  ],
  FighterElement.water: [
    _Placement(height: 150, grounded: true),
    _Placement(height: 190, grounded: true),
    _Placement(height: 143, grounded: true),
    _Placement(height: 240, grounded: true),
  ],
  FighterElement.lightning: [
    _Placement(height: 99),
    _Placement(height: 180),
    _Placement(height: 253, grounded: true),
    _Placement(height: 270, grounded: true),
  ],
  FighterElement.earth: [
    _Placement(height: 152, grounded: true),
    _Placement(height: 133, grounded: true),
    _Placement(height: 155, grounded: true),
    _Placement(height: 233, grounded: true),
  ],
  FighterElement.echo: [
    _Placement(height: 140),
    _Placement(height: 146),
    _Placement(height: 170),
    _Placement(height: 240, grounded: true),
  ],
};

class AbilityEffectVisual {
  final double x;
  final double y;
  final double width;
  final double height;
  final bool flipX;
  final int releaseFrame;
  final int fadeFrame;
  final double durationSeconds;

  const AbilityEffectVisual({
    required this.x,
    required this.y,
    required this.width,
    required this.height,
    required this.flipX,
    required this.releaseFrame,
    required this.fadeFrame,
    required this.durationSeconds,
  });
}

AbilityEffectVisual abilityEffect(
  FighterId fighter,
  int stage, {
  required EventSource source,
  required AbilityId move,
  required double x,
  double? radius,
  int? facing,
}) {
  final boss = source == EventSource.enemy;
  final column = abilityIds.indexOf(move);
  final placement = boss
      ? _bossPlacement[bosses[stage].elementType]![column]
      : _heroPlacement[fighter]![move]!;
  final range = radius ?? 90;
  final diameter =
      (boss || move == AbilityId.ultimate) ? range * 2 : range;
  final width = math.min(460.0, math.max(placement.minWidth ?? 96.0, diameter));
  final dir = facing ?? 1;
  return AbilityEffectVisual(
    x: x + (placement.forward ? width / 2 * dir : 0),
    y: placement.grounded
        ? 458
        : placement.forward
            ? 398
            : 445,
    width: width,
    height: placement.height,
    flipX: dir == -1,
    releaseFrame: column,
    fadeFrame: column + abilityIds.length,
    durationSeconds: move == AbilityId.ultimate ? 0.64 : 0.36,
  );
}
