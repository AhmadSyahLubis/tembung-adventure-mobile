import 'dart:math' as math;
import 'types.dart';

// Arena viewport
const double ARENA_WIDTH = 960;
const double ARENA_HEIGHT = 540;
const double ARENA_FLOOR = 458;

class ArenaViewportRect {
  final double left;
  final double top;
  final double backdropY;
  final double backdropWidth;
  final double backdropHeight;

  const ArenaViewportRect({
    required this.left,
    required this.top,
    required this.backdropY,
    required this.backdropWidth,
    required this.backdropHeight,
  });
}

ArenaViewportRect arenaViewport(double width, double height) {
  final left = (ARENA_WIDTH - width) / 2;
  final top = (ARENA_HEIGHT - height) / 2;
  final coverScale = math.max(width / ARENA_WIDTH, height / ARENA_HEIGHT);
  final backdropHeight = ARENA_HEIGHT * coverScale;
  final floorAlignedTop = ARENA_FLOOR * (1 - coverScale);
  final backdropTop = math.max(
    top + height - backdropHeight,
    math.min(top, floorAlignedTop),
  );

  return ArenaViewportRect(
    left: left,
    top: top,
    backdropY: backdropTop + backdropHeight / 2,
    backdropWidth: ARENA_WIDTH * coverScale,
    backdropHeight: backdropHeight,
  );
}

// Walk cycle
const double WALK_STEP_DISTANCE = 82;
const double WALK_FRAME_SIZE = 448;
const double WALK_BASELINE = 433;

int walkFrame(double distance) =>
    (distance / (WALK_STEP_DISTANCE / 4)).floor() % 8;

// Guard animation
const double GUARD_CELL_SIZE = 448;
const double GUARD_BASELINE = 433;
const double GUARD_ART_HEIGHT = 357;
const double GUARD_TRANSITION = 0.15;
const double BOSS_GUARD_DURATION = 0.58;

int guardFrame(double progress) =>
    math.max(0, math.min(3, (progress * 4).floor()));

int bossGuardFrame(double remaining) => guardFrame(
      math.min(remaining, BOSS_GUARD_DURATION - remaining) / GUARD_TRANSITION,
    );

const double crouchCellSize = 384;
const double crouchBaseline = 366;
const double crouchTransition = 0.2;

int crouchFrame(double progress) => math.min(5, (progress * 6).floor());

// Sprite pose
enum SpritePose { idle, walk, jump, punch, kick, ko }

SpritePose poseForMove(Move move, [FighterId? fighter]) {
  if (move == Move.punch ||
      move == Move.special1 ||
      move == Move.special3 ||
      move == Move.ultimate) {
    return SpritePose.punch;
  }
  if (move == Move.kick ||
      (move == Move.special2 && fighter == FighterId.raka)) {
    return SpritePose.kick;
  }
  return SpritePose.idle;
}

SpritePose poseForMotion(Move move, double y, [FighterId? fighter]) {
  if (move == Move.ko) return SpritePose.ko;
  if (move == Move.punch ||
      move == Move.kick ||
      move == Move.special1 ||
      move == Move.special2 ||
      move == Move.special3 ||
      move == Move.ultimate) {
    return poseForMove(move, fighter);
  }
  if (y > 0) return SpritePose.jump;
  if (move == Move.walk) return SpritePose.walk;
  return SpritePose.idle;
}

// Enemy pose
const double BOCIL_STARTLE_TIME = 0.11;
const List<int> _fleeFrames = [1, 4, 2, 4];
const List<int> _courierFleeFrames = [4, 7, 6, 7];

class EnemyPoseFrame {
  final bool atlas;
  final int frame;
  final bool hasHurtPose;

  const EnemyPoseFrame({
    required this.atlas,
    required this.frame,
    this.hasHurtPose = false,
  });
}

EnemyPoseFrame enemyPose(
  BrawlEnemy enemy, {
  bool isSecondSeason = false,
}) {
  final step = (enemy.walkDistance / 26).floor();
  final stride = step % 2;
  if (!enemy.kind.isBoss) {
    if (enemy.kind == EnemyKind.bocil && enemy.fleeing) {
      final fleeFrames = isSecondSeason ? _courierFleeFrames : _fleeFrames;
      return EnemyPoseFrame(
        atlas: true,
        frame: enemy.actionTime < BOCIL_STARTLE_TIME
            ? 5
            : fleeFrames[step % fleeFrames.length],
      );
    }
    if (isSecondSeason && enemy.action == EnemyAction.hurt) {
      return EnemyPoseFrame(
        atlas: true,
        frame: enemy.kind == EnemyKind.preman ? 6 : 5,
        hasHurtPose: true,
      );
    }
    if (enemy.action == EnemyAction.walk) {
      return EnemyPoseFrame(atlas: true, frame: 1 + stride);
    }
    if (enemy.action == EnemyAction.attack) {
      if (enemy.kind == EnemyKind.bocil ||
          enemy.attackKind == EnemyAttackKind.punch) {
        return const EnemyPoseFrame(atlas: true, frame: 3);
      }
      return EnemyPoseFrame(
        atlas: true,
        frame: enemy.attackKind == EnemyAttackKind.kick ? 4 : 5,
      );
    }
    return const EnemyPoseFrame(atlas: true, frame: 0);
  }
  if (enemy.action == EnemyAction.walk) {
    return EnemyPoseFrame(atlas: true, frame: stride);
  }
  return const EnemyPoseFrame(atlas: false, frame: 0);
}

// Enemy defeat
const double ENEMY_FALL_CELL_SIZE = 576;
const double ENEMY_FALL_BASELINE = 552;
const double ENEMY_FALL_ART_HEIGHT = 460;
const Map<EnemyKind, double> ENEMY_LAND_TIME = {
  EnemyKind.boss: 0.42,
  EnemyKind.miniBoss: 0.4,
  EnemyKind.preman: 0.36,
};

({String atlas, String portrait}) bossDefeatArt(String crew) {
  final folder = 'assets/game/enemies/defeat/$crew';
  return (atlas: '$folder/fall.png', portrait: '$folder/grounded.png');
}

String miniBossArt(String crew, String file) =>
    'assets/game/enemies/minibosses/$crew/$file';

({int frame, double x, double shadowWidth}) enemyFallPose(
  EnemyKind kind,
  double time,
  double x,
  int facing,
) {
  final duration = ENEMY_LAND_TIME[kind]!;
  final progress = math.min(1.0, time / duration);
  final frame = progress < 0.26
      ? 0
      : progress < 0.57
          ? 1
          : progress < 1
              ? 2
              : 3;
  final margin = kind.isBoss ? 114.0 : 96.0;
  final slide = kind.isBoss ? 32.0 : 24.0;
  final restingX = math.max(margin, math.min(960.0 - margin, x - facing * slide));
  return (
    frame: frame,
    x: x + (restingX - x) * progress,
    shadowWidth: 1 + progress * 0.6,
  );
}

// Hero defeat
const double HERO_FALL_CELL_WIDTH = 448;
const double HERO_FALL_CELL_HEIGHT = 336;
const double HERO_FALL_BASELINE = 320;
const double HERO_FALL_ART_HEIGHT = 288;
const double HERO_DEFEAT_TIME = 0.9;

const List<double> _heroFrameStarts = [
  0,
  0.06,
  0.12,
  0.185,
  0.25,
  0.325,
  0.403,
  0.5,
];

({int frame, double x, double shadowWidth}) heroFallPose(
  double time,
  double x,
  int facing,
) {
  int frame = 0;
  for (int i = _heroFrameStarts.length - 1; i >= 0; i--) {
    if (time >= _heroFrameStarts[i]) {
      frame = i;
      break;
    }
  }
  final progress = math.max(0.0, math.min(1.0, time / _heroFrameStarts[6]));
  final restX = math.max(118.0, math.min(842.0, x - facing * 28));
  final slide = progress * (2 - progress);
  return (
    frame: math.max(0, frame),
    x: x + (restX - x) * slide,
    shadowWidth: 1 + 0.48 * slide,
  );
}
