import 'dart:math' as math;
import 'types.dart';

const double MELEE_CELL_SIZE = 384;
const double MELEE_REAR_CELL_WIDTH = 448;
const double MELEE_BASELINE = 370;
const double MELEE_ART_HEIGHT = 320;

const double _TICKS_PER_SECOND = 60;
const double _TICK_TOLERANCE = 0.000001;

class MeleeTimeline {
  final List<int> frameTicks;
  final int impactFrame;
  final double duration;
  final double impactRemaining;

  const MeleeTimeline({
    required this.frameTicks,
    required this.impactFrame,
    required this.duration,
    required this.impactRemaining,
  });
}

MeleeTimeline _timeline(int totalTicks, List<int> frameTicks,
    [int impactFrame = 6]) {
  return MeleeTimeline(
    frameTicks: frameTicks,
    impactFrame: impactFrame,
    duration: totalTicks / _TICKS_PER_SECOND,
    impactRemaining: (totalTicks - frameTicks[impactFrame]) / _TICKS_PER_SECOND,
  );
}

final MeleeTimeline _heroPunch =
    _timeline(18, [0, 1, 2, 3, 4, 5, 6, 8, 10, 12, 14, 16]);
final MeleeTimeline _bossPunch =
    _timeline(25, [0, 1, 3, 4, 6, 7, 9, 11, 14, 17, 20, 23]);

final Map<MeleeMove, MeleeTimeline> _heroRear = {
  MeleeMove.punch: _timeline(19, [0, 1, 3, 5, 7, 10, 13, 16], 4),
  MeleeMove.kick: _timeline(25, [0, 2, 4, 6, 9, 12, 16, 21], 4),
};

final Map<MeleeMove, MeleeTimeline> _bossRear = {
  MeleeMove.punch: _timeline(25, [0, 2, 4, 7, 10, 13, 17, 21], 4),
  MeleeMove.kick: _timeline(29, [0, 2, 5, 8, 12, 15, 20, 25], 4),
};

final Map<KickStyle, MeleeTimeline> _heroKicks = {
  KickStyle.front: _timeline(24, [0, 1, 2, 3, 5, 6, 8, 10, 12, 15, 18, 21]),
  KickStyle.high: _timeline(25, [0, 1, 2, 4, 6, 8, 9, 11, 13, 16, 19, 22]),
  KickStyle.spin: _timeline(27, [0, 2, 4, 6, 7, 9, 11, 13, 15, 18, 21, 24]),
};

final Map<KickStyle, MeleeTimeline> _bossKicks = {
  KickStyle.front: _timeline(27, [0, 2, 4, 6, 7, 9, 11, 13, 16, 19, 22, 25]),
  KickStyle.high: _timeline(29, [0, 2, 4, 6, 8, 10, 12, 14, 17, 20, 23, 26]),
  KickStyle.spin: _timeline(31, [0, 2, 4, 7, 9, 11, 13, 15, 18, 21, 24, 28]),
};

const Map<FighterId, KickStyle> _heroStyles = {
  FighterId.raka: KickStyle.high,
  FighterId.nala: KickStyle.front,
  FighterId.bima: KickStyle.front,
  FighterId.sari: KickStyle.front,
  FighterId.fatih: KickStyle.spin,
};

const List<KickStyle> _bossStyles = [
  KickStyle.spin,
  KickStyle.front,
  KickStyle.high,
  KickStyle.front,
  KickStyle.front,
  KickStyle.front,
  KickStyle.spin,
  KickStyle.high,
  KickStyle.front,
  KickStyle.front,
];

const MeleeSides initialMeleeSides =
    MeleeSides(punch: MeleeSide.rear, kick: MeleeSide.rear);

MeleeSides alternateMeleeSide(MeleeSides sides, MeleeMove move) =>
    sides.toggled(move);

KickStyle heroKickStyle(FighterId id, [MeleeSide side = MeleeSide.lead]) =>
    side == MeleeSide.rear ? KickStyle.front : _heroStyles[id]!;

KickStyle bossKickStyle(int stage, [MeleeSide side = MeleeSide.lead]) =>
    side == MeleeSide.rear ? KickStyle.front : _bossStyles[stage];

MeleeTimeline heroMelee(
  FighterId id,
  MeleeMove move, [
  MeleeSide side = MeleeSide.lead,
]) {
  if (side == MeleeSide.rear) return _heroRear[move]!;
  return move == MeleeMove.punch
      ? _heroPunch
      : _heroKicks[heroKickStyle(id)]!;
}

MeleeTimeline bossMelee(
  int stage,
  MeleeMove move, [
  MeleeSide side = MeleeSide.lead,
]) {
  if (side == MeleeSide.rear) return _bossRear[move]!;
  return move == MeleeMove.punch
      ? _bossPunch
      : _bossKicks[bossKickStyle(stage)]!;
}

int meleeFrame(MeleeTimeline motion, double remaining) {
  final elapsedTicks =
      (motion.duration - remaining) * _TICKS_PER_SECOND + _TICK_TOLERANCE;
  final next = motion.frameTicks.indexWhere((tick) => tick > elapsedTicks);
  return next == -1 ? motion.frameTicks.length - 1 : math.max(0, next - 1);
}

int meleeAtlasFrame(
  MeleeMove move,
  MeleeSide side,
  MeleeTimeline motion,
  double remaining,
) {
  final offset = side == MeleeSide.rear && move == MeleeMove.kick
      ? _heroRear[MeleeMove.punch]!.frameTicks.length
      : 0;
  return offset + meleeFrame(motion, remaining);
}

bool isMeleeWindup(MeleeTimeline motion, double remaining) {
  return remaining >
      motion.impactRemaining + _TICK_TOLERANCE / _TICKS_PER_SECOND;
}

bool crossedImpact(MeleeTimeline motion, double before, double after) {
  return isMeleeWindup(motion, before) && !isMeleeWindup(motion, after);
}

bool canLinkMelee(MeleeTimeline motion, double remaining) {
  return remaining <= math.min(0.12, motion.impactRemaining * 0.55);
}
