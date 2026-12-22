import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flame/sprite.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../engine/abilities.dart';
import '../engine/ability_effects.dart';
import '../engine/animation_helpers.dart';
import '../engine/brawl.dart';
import '../engine/data.dart';
import '../engine/encounters.dart';
import '../engine/hero_sprite_framing.dart';
import '../engine/input_hub.dart';
import '../engine/melee_motion.dart';
import '../engine/types.dart';
import 'encounter_effects.dart';

const double _STRIKE_BLEND_TIME = 0.065;
const _seasonTwoBossHeights = [172.0, 167.0, 175.0, 171.0, 176.0];
const _arenaAtlasScale = 0.625;
const _arenaImageHeightLimit = 640;
const _arenaDecodeBatchSize = 3;

class _SpriteSource {
  final ui.Image? fullImage;
  final ui.Image texture;
  final Vector2 logicalSize;
  final Sprite? portrait;
  final SpriteSheet? sheet;

  _SpriteSource.image(ui.Image image, this.logicalSize)
      : fullImage = image,
        texture = image,
        portrait = Sprite(image),
        sheet = null;

  _SpriteSource.sheet(SpriteSheet atlas, this.logicalSize)
      : fullImage = null,
        texture = atlas.image,
        portrait = null,
        sheet = atlas;

  double width() => logicalSize.x;
  double height() => logicalSize.y;

  Sprite spriteAt(int frame) {
    final atlas = sheet;
    if (atlas == null) return portrait!;
    return atlas.getSpriteById(frame.clamp(0, atlas.rows * atlas.columns - 1));
  }
}

Future<_SpriteSource> _decodeArenaTexture(
  String path, {
  Vector2? cellSize,
  bool keepOriginalSize = false,
}) async {
  final bytes = await rootBundle.load(path);
  final buffer = await ui.ImmutableBuffer.fromUint8List(
    bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
  );
  try {
    final descriptor = await ui.ImageDescriptor.encoded(buffer);
    try {
      final decodedCell = cellSize == null
          ? null
          : Vector2(
              (cellSize.x * _arenaAtlasScale).roundToDouble(),
              (cellSize.y * _arenaAtlasScale).roundToDouble(),
            );
      final int targetWidth;
      final int targetHeight;
      if (cellSize != null && decodedCell != null) {
        targetWidth = (descriptor.width * decodedCell.x / cellSize.x).round();
        targetHeight = (descriptor.height * decodedCell.y / cellSize.y).round();
      } else {
        targetHeight = keepOriginalSize
            ? descriptor.height
            : math.min(descriptor.height, _arenaImageHeightLimit);
        targetWidth =
            (descriptor.width * targetHeight / descriptor.height).round();
      }
      final codec = await descriptor.instantiateCodec(
        targetWidth: targetWidth,
        targetHeight: targetHeight,
      );
      try {
        final frame = await codec.getNextFrame();
        if (cellSize != null && decodedCell != null) {
          return _SpriteSource.sheet(
            SpriteSheet(image: frame.image, srcSize: decodedCell),
            cellSize,
          );
        }
        return _SpriteSource.image(
          frame.image,
          Vector2(descriptor.width.toDouble(), descriptor.height.toDouble()),
        );
      } finally {
        codec.dispose();
      }
    } finally {
      descriptor.dispose();
    }
  } finally {
    buffer.dispose();
  }
}

class _PoseSnapshot {
  String textureKey;
  int? frame;
  double originX;
  double originY;
  double scaleX;
  double scaleY;
  bool flipX;
  double rotation;

  _PoseSnapshot({
    required this.textureKey,
    this.frame,
    required this.originX,
    required this.originY,
    required this.scaleX,
    required this.scaleY,
    required this.flipX,
    required this.rotation,
  });

  _PoseSnapshot copy() => _PoseSnapshot(
        textureKey: textureKey,
        frame: frame,
        originX: originX,
        originY: originY,
        scaleX: scaleX,
        scaleY: scaleY,
        flipX: flipX,
        rotation: rotation,
      );
}

class _EnemyViewState {
  _PoseSnapshot current;
  _PoseSnapshot? previous;
  double fade = 0;
  int strikeNumber = 0;

  _EnemyViewState(this.current);
}

abstract class _ArenaVfx {
  double age = 0;
  final double duration;

  _ArenaVfx(this.duration);

  bool get done => age >= duration;

  void update(double dt) {
    age += dt;
  }

  void render(Canvas canvas);
}

class _DustVfx extends _ArenaVfx {
  final double x;
  final bool isLand;

  _DustVfx({required this.x, required this.isLand})
      : super(isLand ? 0.28 : 0.17);

  @override
  void render(Canvas canvas) {
    final t = (age / duration).clamp(0.0, 1.0);
    final baseAlpha = isLand ? 0.65 : 0.34;
    final alpha = baseAlpha * (1.0 - t);
    final sx = 1.0 + 0.7 * t;
    final sy = 1.0 - 0.7 * t;
    final w = (isLand ? 70.0 : 34.0) * sx;
    final h = 10.0 * sy;
    final paint = Paint()
      ..color = const Color(0xFFE2D6BC).withValues(alpha: alpha);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(x, 455), width: w, height: h),
      paint,
    );
  }
}

class _EncounterReleaseVfx extends _ArenaVfx {
  final BrawlEvent event;
  final BossDefinition boss;
  final BossSkillShape shape;

  _EncounterReleaseVfx(this.event, this.boss, this.shape)
      : super(event.move == Move.ultimate ? 0.68 : 0.48);

  @override
  void render(Canvas canvas) {
    final mini = event.kind == EnemyKind.miniBoss;
    drawEncounterRelease(
      canvas,
      zones: event.zones,
      element: boss.elementType,
      shape: shape,
      color: mini ? Color(boss.color) : encounterEffectColor(boss.elementType),
      progress: (age / duration).clamp(0.0, 1.0),
      miniBoss: mini,
      facing: event.facing ?? 1,
    );
  }
}

class _FloatingLabelVfx extends _ArenaVfx {
  final String text;
  final double startX;
  final double startY;
  final double liftY;
  final double fontSize;
  final Color color;
  final Color strokeColor;

  _FloatingLabelVfx({
    required this.text,
    required this.startX,
    required this.startY,
    required double duration,
    required this.liftY,
    required this.fontSize,
    required this.color,
    required this.strokeColor,
  }) : super(duration);

  @override
  void render(Canvas canvas) {
    final t = (age / duration).clamp(0.0, 1.0);
    final y = startY + liftY * t;
    final alpha = 1.0 - t;
    _drawOutlinedText(
      canvas,
      text: text,
      x: startX,
      y: y,
      fontSize: fontSize,
      color: color.withValues(alpha: alpha),
      strokeColor: strokeColor.withValues(alpha: alpha),
      strokeWidth: 4.5,
    );
  }
}

class _AbilitySpriteVfx extends _ArenaVfx {
  final _SpriteSource source;
  final AbilityEffectVisual visual;

  _AbilitySpriteVfx({required this.source, required this.visual})
      : super(visual.durationSeconds);

  @override
  void render(Canvas canvas) {
    final t = (age / duration).clamp(0.0, 1.0);
    final alpha = 1.0 - (t * t); // Quad.In fade
    final frame = t >= 0.43 ? visual.fadeFrame : visual.releaseFrame;
    final sprite = source.spriteAt(frame);
    final sx = visual.width / source.width();
    final sy = visual.height / source.height();
    final originY = EFFECT_BASELINE / EFFECT_CELL_SIZE;

    canvas.save();
    canvas.translate(visual.x, visual.y);
    canvas.scale(visual.flipX ? -sx : sx, sy);
    canvas.translate(-0.5 * source.width(), -originY * source.height());
    sprite.render(
      canvas,
      size: source.logicalSize,
      overridePaint: Paint()
        ..color = Color.fromRGBO(255, 255, 255, alpha)
        ..filterQuality = FilterQuality.low,
    );
    canvas.restore();
  }
}

enum _GeomEffectKind {
  finisher,
  shield,
  burst,
  stageSpecial,
  kickArc,
  defaultOval,
}

class _GeomVfx extends _ArenaVfx {
  final _GeomEffectKind kind;
  final double x;
  final double y;
  final Color color;
  final double targetScale;
  final MeleeCombo? finisher;
  final BrawlEventType eventType;
  final int stageIndex;
  final int direction;

  _GeomVfx({
    required this.kind,
    required this.x,
    required this.y,
    required this.color,
    required this.targetScale,
    required double duration,
    this.finisher,
    required this.eventType,
    required this.stageIndex,
    required this.direction,
  }) : super(duration);

  @override
  void render(Canvas canvas) {
    final t = (age / duration).clamp(0.0, 1.0);
    final alpha = 1.0 - t;
    final scale = 1.0 + (targetScale - 1.0) * t;

    canvas.save();
    canvas.translate(x, y);
    canvas.scale(scale, scale);

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..color = color.withValues(alpha: 0.9 * alpha);

    switch (kind) {
      case _GeomEffectKind.finisher:
        final reach = finisher == MeleeCombo.sweep ? 78.0 : 56.0;
        canvas.drawOval(
          Rect.fromCenter(center: Offset.zero, width: reach * 2, height: 28),
          paint,
        );
        canvas.drawOval(
          Rect.fromCenter(
              center: Offset.zero, width: reach * 1.48, height: 17),
          paint,
        );
      case _GeomEffectKind.shield:
        paint.color = color.withValues(alpha: 0.8 * alpha);
        canvas.drawOval(
          Rect.fromCenter(center: Offset.zero, width: 100, height: 125),
          paint,
        );
      case _GeomEffectKind.burst:
        final radius = eventType == BrawlEventType.ko ? 37.0 : 23.0;
        canvas.drawCircle(Offset.zero, radius, paint);
        for (int i = 0; i < 8; i++) {
          final a = i * math.pi / 4;
          canvas.drawLine(
            Offset(math.cos(a) * 8, math.sin(a) * 8),
            Offset(math.cos(a) * 42, math.sin(a) * 42),
            paint,
          );
        }
      case _GeomEffectKind.stageSpecial:
        paint.color = color.withValues(alpha: 0.85 * alpha);
        switch (bosses[stageIndex].elementType) {
          case FighterElement.wind:
            canvas.drawOval(
                Rect.fromCenter(center: Offset.zero, width: 150, height: 50),
                paint);
            canvas.drawOval(
                Rect.fromCenter(center: Offset.zero, width: 95, height: 32),
                paint);
          case FighterElement.water:
            canvas.drawOval(
                Rect.fromCenter(
                    center: const Offset(0, 16), width: 170, height: 38),
                paint);
            canvas.drawOval(
                Rect.fromCenter(
                    center: const Offset(0, 5), width: 120, height: 26),
                paint);
          case FighterElement.lightning:
            canvas.drawLine(
                const Offset(-70, -40), const Offset(-15, 4), paint);
            canvas.drawLine(
                const Offset(-15, 4), const Offset(-35, 35), paint);
            canvas.drawLine(
                const Offset(-35, 35), const Offset(75, -6), paint);
          case FighterElement.earth:
            canvas.drawRect(const Rect.fromLTWH(-64, 6, 128, 34), paint);
            canvas.drawLine(const Offset(-80, 40), const Offset(80, 40), paint);
          case FighterElement.echo:
            canvas.drawCircle(Offset.zero, 70, paint);
            canvas.drawCircle(Offset.zero, 42, paint);
            canvas.drawCircle(Offset.zero, 18, paint);
          case FighterElement.fire:
            break;
        }
      case _GeomEffectKind.kickArc:
        paint
          ..strokeWidth = 4
          ..color = const Color(0xFFFFF4DF).withValues(alpha: 0.72 * alpha);
        final startAngle = math.pi * (direction == 1 ? 1.26 : 1.1);
        final endAngle = math.pi * (direction == 1 ? 1.9 : 1.74);
        canvas.drawArc(
          Rect.fromCircle(
              center: Offset(-26.0 * direction, 20), radius: 36),
          startAngle,
          endAngle - startAngle,
          false,
          paint,
        );
      case _GeomEffectKind.defaultOval:
        paint
          ..strokeWidth = 4
          ..color = Colors.white.withValues(alpha: 0.8 * alpha);
        canvas.drawOval(
            Rect.fromCenter(center: Offset.zero, width: 58, height: 25),
            paint);
    }

    canvas.restore();
  }
}

void _drawOutlinedText(
  Canvas canvas, {
  required String text,
  required double x,
  required double y,
  required double fontSize,
  required Color color,
  required Color strokeColor,
  double strokeWidth = 5,
}) {
  if (text.isEmpty) return;
  final strokePainter = TextPainter(
    text: TextSpan(
      text: text,
      style: TextStyle(
        fontSize: fontSize,
        fontWeight: FontWeight.w900,
        letterSpacing: 0.4,
        foreground: Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth
          ..color = strokeColor,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();

  final fillPainter = TextPainter(
    text: TextSpan(
      text: text,
      style: TextStyle(
        fontSize: fontSize,
        fontWeight: FontWeight.w900,
        letterSpacing: 0.4,
        color: color,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();

  final offset = Offset(x - fillPainter.width / 2, y - fillPainter.height / 2);
  strokePainter.paint(canvas, offset);
  fillPainter.paint(canvas, offset);
}

class TembungArenaGame extends FlameGame {
  final FighterId player;
  final int stageIndex;
  final Difficulty difficulty;
  final InputHub inputHub;
  final bool Function() isPaused;
  final int Function() getContinueToken;
  final void Function(BrawlState state) onSnapshot;
  final void Function(BrawlEvent event, FighterId fighter) onEvent;
  final void Function(bool won, int wave) onFinish;
  final VoidCallback? onReady;

  late BrawlState _brawl;
  late final HeroSpriteFraming _heroFraming;
  final Map<String, _SpriteSource> _sources = {};
  final Map<int, _EnemyViewState> _enemyViews = {};
  final List<_ArenaVfx> _vfxList = [];

  _PoseSnapshot? _heroCurrent;
  _PoseSnapshot? _heroPrevious;
  double _heroFade = 0;
  double _heroFadeDuration = 0.1;
  int _heroStrikeNumber = 0;
  static const double _fighterDrawScale = 1.18;
  double _heroGuard = 0;

  String _bannerText = 'GELOMBANG 1 / $mainBossWave';
  double _bannerAge = 0;
  double _bannerDuration = 1.26;
  bool _bannerPop = false;

  double _time = 0;
  double _accumulator = 0;
  int _frame = 0;
  bool _finished = false;
  double _finishDelay = 0;
  bool _finishDispatched = false;
  int _seenContinueToken = 0;
  bool _loaded = false;
  bool _removed = false;

  bool get _isSecondSeason => stageIndex >= firstSeasonStageCount;

  double _enemyHeight(EnemyKind kind) => switch (kind) {
        EnemyKind.boss => _isSecondSeason
            ? _seasonTwoBossHeights[stageIndex - firstSeasonStageCount]
            : 187.0,
        EnemyKind.miniBoss => miniBosses[stageIndex].height,
        EnemyKind.bocil => _isSecondSeason ? 144.0 : 103.0,
        EnemyKind.preman => 151.0,
      };

  double _enemyShadowWidth(EnemyKind kind) => switch (kind) {
        EnemyKind.boss => 125 * _enemyHeight(kind) / 187,
        EnemyKind.miniBoss => 104,
        _ => 86,
      };

  TembungArenaGame({
    required this.player,
    required this.stageIndex,
    required this.difficulty,
    required this.inputHub,
    required this.isPaused,
    required this.getContinueToken,
    required this.onSnapshot,
    required this.onEvent,
    required this.onFinish,
    this.onReady,
  }) {
    _brawl = createBrawl(player, stageIndex, difficulty);
    _seenContinueToken = getContinueToken();
  }

  @override
  Color backgroundColor() => const Color(0xFF1D202A);

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    if (_removed) return;
    final stage = stages[stageIndex];
    final crew = stage.enemyCrew;
    final assetId = fighterAssetId(player);

    Future<void> loadImage(String key, String path) async {
      final source = await _decodeArenaTexture(
        path,
        keepOriginalSize: key == 'stage',
      );
      if (_removed) {
        source.texture.dispose();
      } else {
        _sources[key] = source;
      }
    }

    Future<void> loadSheet(
      String key,
      String path,
      double cellW,
      double cellH,
    ) async {
      final source = await _decodeArenaTexture(
        path,
        cellSize: Vector2(cellW, cellH),
      );
      if (_removed) {
        source.texture.dispose();
      } else {
        _sources[key] = source;
      }
    }

    final loaders = <Future<void> Function()>[
      () => rootBundle.loadString(heroSpriteFramingAsset).then((json) {
        _heroFraming = HeroSpriteFraming.fromJson(json);
      }),
      () => loadImage('stage', stage.image),
      () => loadImage('boss', bosses[stageIndex].image),
      () => loadSheet('boss-fall', bossDefeatArt(crew).atlas,
          ENEMY_FALL_CELL_SIZE, ENEMY_FALL_CELL_SIZE),
      () => loadSheet('preman-fall', 'assets/game/enemies/crews/$crew/preman-fall.png',
          ENEMY_FALL_CELL_SIZE, ENEMY_FALL_CELL_SIZE),
      () => loadSheet('boss-skills', 'assets/game/enemies/skills/$crew.png',
          WALK_FRAME_SIZE, WALK_FRAME_SIZE),
      () => loadSheet('boss-guard', 'assets/game/enemies/guard/$crew.png',
          GUARD_CELL_SIZE, GUARD_CELL_SIZE),
      if (!_isSecondSeason)
        () => loadSheet('boss-effects', 'assets/game/effects/bosses/$crew.png',
            EFFECT_CELL_SIZE, EFFECT_CELL_SIZE),
      () => loadSheet('preman-moves', 'assets/game/enemies/crews/$crew/preman.png',
          512, 512),
      () => loadSheet(
          'bocil-moves', 'assets/game/enemies/crews/$crew/bocil.png', 512, 512),
      () => loadSheet('boss-moves',
          bosses[stageIndex].image.replaceAll('.png', '-moves.png'), 627, 627),
      () => loadImage('miniBoss', miniBossArt(crew, 'portrait.png')),
      () => loadSheet('miniBoss-moves', miniBossArt(crew, 'moves.png'), 627, 627),
      () => loadSheet('miniBoss-fall', miniBossArt(crew, 'fall.png'),
          ENEMY_FALL_CELL_SIZE, ENEMY_FALL_CELL_SIZE),
      () => loadSheet('miniBoss-skills', miniBossArt(crew, 'skills.png'),
          WALK_FRAME_SIZE, WALK_FRAME_SIZE),
      () => loadSheet('miniBoss-guard', miniBossArt(crew, 'guard.png'),
          GUARD_CELL_SIZE, GUARD_CELL_SIZE),
      () => loadSheet('miniBoss-punch-cycle', miniBossArt(crew, 'punch.webp'),
          MELEE_CELL_SIZE, MELEE_CELL_SIZE),
      () => loadSheet('miniBoss-kick-cycle', miniBossArt(crew, 'kick.webp'),
          MELEE_CELL_SIZE, MELEE_CELL_SIZE),
      () => loadSheet('miniBoss-rear-cycle', miniBossArt(crew, 'rear.webp'),
          MELEE_REAR_CELL_WIDTH, MELEE_CELL_SIZE),
      () => loadSheet('hero-effects', 'assets/game/effects/fighters/$assetId.png',
          EFFECT_CELL_SIZE, EFFECT_CELL_SIZE),
      () => loadImage('${player.name}-idle', fighters[player]!.portrait),
      () => loadSheet('${player.name}-skills',
          'assets/game/fighters/skills/$assetId.png', WALK_FRAME_SIZE, WALK_FRAME_SIZE),
      () => loadSheet('${player.name}-guard',
          'assets/game/fighters/guard/$assetId.png', GUARD_CELL_SIZE, GUARD_CELL_SIZE),
      () => loadSheet('${player.name}-crouch',
          'assets/game/fighters/crouch/$assetId.webp', crouchCellSize, crouchCellSize),
      () => loadSheet('${player.name}-walk',
          'assets/game/fighters/walk/$assetId.png', WALK_FRAME_SIZE, WALK_FRAME_SIZE),
      () => loadSheet('${player.name}-punch-cycle',
          'assets/game/fighters/melee/$assetId-punch.webp',
          MELEE_CELL_SIZE, MELEE_CELL_SIZE),
      () => loadSheet('${player.name}-kick-cycle',
          'assets/game/fighters/melee/$assetId-kick.webp',
          MELEE_CELL_SIZE, MELEE_CELL_SIZE),
      () => loadSheet('${player.name}-rear-cycle',
          'assets/game/fighters/melee/$assetId-rear.webp',
          MELEE_REAR_CELL_WIDTH, MELEE_CELL_SIZE),
      () => loadSheet('boss-punch-cycle',
          'assets/game/enemies/melee/$crew-punch.webp',
          MELEE_CELL_SIZE, MELEE_CELL_SIZE),
      () => loadSheet('boss-kick-cycle',
          'assets/game/enemies/melee/$crew-kick.webp',
          MELEE_CELL_SIZE, MELEE_CELL_SIZE),
      () => loadSheet('boss-rear-cycle',
          'assets/game/enemies/melee/$crew-rear.webp',
          MELEE_REAR_CELL_WIDTH, MELEE_CELL_SIZE),
      () => loadImage('${player.name}-jump', heroJumpAsset(player)),
      () => loadSheet('hero-fall', 'assets/game/fighters/defeat/$assetId.webp',
          HERO_FALL_CELL_WIDTH, HERO_FALL_CELL_HEIGHT),
    ];
    for (var first = 0;
        first < loaders.length && !_removed;
        first += _arenaDecodeBatchSize) {
      await Future.wait(
        loaders.skip(first).take(_arenaDecodeBatchSize).map((load) => load()),
      );
    }

    if (_removed) return;
    _loaded = true;
    onSnapshot(_brawl.clone());
    onReady?.call();
  }

  @override
  void onRemove() {
    _removed = true;
    _loaded = false;
    _vfxList.clear();
    for (final source in _sources.values) {
      source.texture.dispose();
    }
    _sources.clear();
    super.onRemove();
  }

  void _spawnEffect(BrawlEvent event) {
    if (event.type == BrawlEventType.wave) {
      _bannerText = _brawl.wave >= miniBossWave
          ? '${_brawl.enemies.single.name.toUpperCase()} MUNCUL'
          : 'GELOMBANG ${_brawl.wave} / $mainBossWave';
      _bannerAge = 0;
      _bannerDuration = 1.4;
      _bannerPop = true;
      return;
    }
    if (event.type == BrawlEventType.flee) {
      _vfxList.add(_FloatingLabelVfx(
        text: 'KABUR!',
        startX: event.x,
        startY: 305,
        duration: 0.65,
        liftY: -45,
        fontSize: 18,
        color: const Color(0xFFFFE8A8),
        strokeColor: const Color(0xFF21232B),
      ));
      return;
    }
    if (event.type == BrawlEventType.land ||
        event.type == BrawlEventType.step) {
      _vfxList.add(_DustVfx(
        x: event.x,
        isLand: event.type == BrawlEventType.land,
      ));
      return;
    }
    if (event.type != BrawlEventType.attack &&
        event.type != BrawlEventType.hit &&
        event.type != BrawlEventType.guard &&
        event.type != BrawlEventType.ko &&
        event.type != BrawlEventType.shield &&
        event.type != BrawlEventType.dash) {
      return;
    }

    final ability = event.move?.asAbilityId;
    if (event.type == BrawlEventType.attack && ability != null) {
      if (event.source == EventSource.enemy &&
          usesEncounterEffect(stageIndex, event.kind)) {
        final skill = bossSkillFor(stageIndex, event.kind!, ability);
        _vfxList.add(
          _EncounterReleaseVfx(event, bosses[stageIndex], skill.shape),
        );
        return;
      }
      final key =
          event.source == EventSource.hero ? 'hero-effects' : 'boss-effects';
      final src = _sources[key];
      if (src != null) {
        final visual = abilityEffect(
          player,
          stageIndex,
          source: event.source,
          move: ability,
          x: event.x,
          radius: event.radius,
          facing: event.facing,
        );
        _vfxList.add(_AbilitySpriteVfx(source: src, visual: visual));
        return;
      }
    }

    final colorHex = event.source == EventSource.hero
        ? fighters[player]!.accentRgb
        : (event.kind?.isBoss == true ||
                event.attackKind == EnemyAttackKind.special)
            ? bosses[stageIndex].color
            : 0xFFF3D6A1;
    final color = Color(colorHex);
    final strikeX = event.kickStyle != null && event.facing != null
        ? event.x + event.facing! * 74
        : event.x;
    final baseEffectY = event.type == BrawlEventType.shield
        ? 390.0
        : (event.kickStyle == KickStyle.high ||
                event.kickStyle == KickStyle.spin)
            ? 312.0
            : 365.0;
    final effectY = ARENA_FLOOR - (ARENA_FLOOR - baseEffectY) * _fighterDrawScale;

    final double dur = ability == AbilityId.ultimate
        ? 0.62
        : ability != null
            ? 0.38
            : 0.22;
    final double targetScale = ability != null ? 1.14 : 1.45;

    if (event.finisher != null) {
      _vfxList.add(_GeomVfx(
        kind: _GeomEffectKind.finisher,
        x: strikeX,
        y: effectY,
        color: color,
        targetScale: targetScale,
        duration: dur,
        finisher: event.finisher,
        eventType: event.type,
        stageIndex: stageIndex,
        direction: event.facing ?? 1,
      ));
    } else if (event.type == BrawlEventType.shield) {
      _vfxList.add(_GeomVfx(
        kind: _GeomEffectKind.shield,
        x: strikeX,
        y: effectY,
        color: color,
        targetScale: targetScale,
        duration: dur,
        eventType: event.type,
        stageIndex: stageIndex,
        direction: event.facing ?? 1,
      ));
    } else if (event.type == BrawlEventType.hit ||
        event.type == BrawlEventType.ko ||
        event.type == BrawlEventType.guard) {
      _vfxList.add(_GeomVfx(
        kind: _GeomEffectKind.burst,
        x: strikeX,
        y: effectY,
        color: color,
        targetScale: targetScale,
        duration: dur,
        eventType: event.type,
        stageIndex: stageIndex,
        direction: event.facing ?? 1,
      ));
    } else if (event.source == EventSource.enemy &&
        event.attackKind == EnemyAttackKind.special) {
      _vfxList.add(_GeomVfx(
        kind: _GeomEffectKind.stageSpecial,
        x: strikeX,
        y: effectY,
        color: color,
        targetScale: targetScale,
        duration: dur,
        eventType: event.type,
        stageIndex: stageIndex,
        direction: event.facing ?? 1,
      ));
    } else if (event.kickStyle == KickStyle.spin ||
        event.kickStyle == KickStyle.high) {
      _vfxList.add(_GeomVfx(
        kind: _GeomEffectKind.kickArc,
        x: strikeX,
        y: effectY,
        color: color,
        targetScale: targetScale,
        duration: dur,
        eventType: event.type,
        stageIndex: stageIndex,
        direction: event.facing ?? 1,
      ));
    } else {
      _vfxList.add(_GeomVfx(
        kind: _GeomEffectKind.defaultOval,
        x: strikeX,
        y: effectY,
        color: color,
        targetScale: targetScale,
        duration: dur,
        eventType: event.type,
        stageIndex: stageIndex,
        direction: event.facing ?? 1,
      ));
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (!_loaded) return;
    final clampedDt = math.min(dt, 0.08);
    _time += clampedDt;
    _bannerAge += clampedDt;

    for (final vfx in _vfxList) {
      vfx.update(clampedDt);
    }
    _vfxList.removeWhere((vfx) => vfx.done);

    if (_finished && !_finishDispatched) {
      _finishDelay += clampedDt;
      if (_finishDelay >= 0.55) {
        _finishDispatched = true;
        onFinish(_brawl.phase == BrawlPhase.victory, _brawl.wave);
      }
    }

    if (isPaused()) {
      clearMeleeInput(_brawl.hero);
      return;
    }

    final continueToken = getContinueToken();
    if (continueToken != _seenContinueToken) {
      _seenContinueToken = continueToken;
      if (_brawl.phase == BrawlPhase.dialogue) {
        advanceBrawl(_brawl);
        for (final event in _brawl.events) {
          onEvent(event, player);
          _spawnEffect(event);
        }
        onSnapshot(_brawl.clone());
      }
    }

    if (_brawl.phase == BrawlPhase.dialogue) return;
    _accumulator += clampedDt;
    int steps = 0;
    var publishSnapshot = false;
    while (_accumulator >= 1 / 60 && steps < 5 && !_finished) {
      final controls = inputHub.read();
      stepBrawl(_brawl, 1 / 60, controls);
      for (final event in _brawl.events) {
        onEvent(event, player);
        _spawnEffect(event);
      }
      _frame++;
      publishSnapshot |= _frame % 6 == 0 ||
          _brawl.events.any((event) =>
              event.type != BrawlEventType.step &&
              event.type != BrawlEventType.land);
      if (_brawl.phase == BrawlPhase.victory ||
          _brawl.phase == BrawlPhase.defeat) {
        _finished = true;
        publishSnapshot = true;
      }
      if (_brawl.phase == BrawlPhase.dialogue) {
        publishSnapshot = true;
        _accumulator = 0;
        break;
      }
      _accumulator -= 1 / 60;
      steps++;
    }
    if (publishSnapshot) onSnapshot(_brawl.clone());

    _syncHeroVisual(clampedDt);
    _syncEnemiesVisual(clampedDt);
  }

  void _syncHeroVisual(double dt) {
    final hero = _brawl.hero;
    final height = (hero.id == FighterId.bima ? 183.0 : 172.0) * _fighterDrawScale;

    if (hero.hp <= 0) {
      final fall = heroFallPose(hero.downTime, hero.x, hero.facing);
      _heroPrevious = null;
      _heroFade = 0;
      _heroCurrent = _PoseSnapshot(
        textureKey: 'hero-fall',
        frame: fall.frame,
        originX: 0.5,
        originY: HERO_FALL_BASELINE / HERO_FALL_CELL_HEIGHT,
        scaleX: height / HERO_FALL_ART_HEIGHT,
        scaleY: height / HERO_FALL_ART_HEIGHT,
        flipX: hero.facing == -1,
        rotation: 0,
      );
      return;
    }

    final pose = poseForMotion(hero.action, hero.y, hero.id);
    final jumpFrame = pose == SpritePose.jump
        ? _heroFraming.jumpTransitionFrame(hero.y)
        : null;
    final crouching = jumpFrame != null ||
        (hero.crouchProgress > 0.000001 &&
            (hero.action == Move.crouch || hero.action == Move.idle || hero.action == Move.walk));
    final walking = pose == SpritePose.walk;
    final melee = hero.action.asMeleeMove;
    final guardStep = dt / GUARD_TRANSITION;
    _heroGuard = (_heroGuard + (hero.guarding ? guardStep : -guardStep))
        .clamp(0.0, 1.0);
    final guarding = !crouching &&
        (hero.action == Move.guard || hero.action == Move.idle) &&
            _heroGuard > 0;
    final cast =
        hero.cast != null && hero.action == hero.cast!.move.asMove
            ? hero.cast
            : null;
    final side = melee != null ? hero.meleeSides[melee] : MeleeSide.lead;

    final String textureKey;
    if (cast != null) {
      textureKey = '${hero.id.name}-skills';
    } else if (guarding) {
      textureKey = '${hero.id.name}-guard';
    } else if (melee != null) {
      textureKey =
          '${hero.id.name}-${side == MeleeSide.rear ? 'rear' : melee.name}-cycle';
    } else if (crouching) {
      textureKey = '${hero.id.name}-crouch';
    } else {
      textureKey = '${hero.id.name}-${pose.name}';
    }

    final int? frame = cast != null
        ? abilityFrame(cast, hero.actionTime)
        : guarding
            ? guardFrame(_heroGuard)
            : melee != null
                ? meleeAtlasFrame(
                    melee,
                    side,
                    heroMelee(hero.id, melee, side),
                    hero.actionTime,
                  )
                : crouching
                    ? jumpFrame ?? crouchFrame(hero.crouchProgress)
                    : walking
                        ? walkFrame(hero.travelDistance)
                        : null;

    final prevKey = _heroCurrent?.textureKey;
    final linked = melee != null &&
        hero.strikeNumber != _heroStrikeNumber &&
        (prevKey?.endsWith('-cycle') ?? false);
    _heroStrikeNumber = hero.strikeNumber;

    if (linked || prevKey != textureKey) {
      final isPrevSheet = prevKey != null &&
          RegExp(r'-(walk|skills|punch-cycle|kick-cycle|rear-cycle|guard|crouch)$')
              .hasMatch(prevKey);
      final canBlend = linked || (frame == null && !isPrevSheet);
      if (canBlend && _heroCurrent != null) {
        _heroPrevious = _heroCurrent!.copy();
      }
      _heroFadeDuration = linked ? _STRIKE_BLEND_TIME : 0.1;
      _heroFade = canBlend ? _heroFadeDuration : 0;
    }

    _heroFade = math.max(0.0, _heroFade - dt);
    final src = _sources[textureKey] ?? _sources['${hero.id.name}-idle']!;
    final animation = cast != null
        ? HeroAnimation.skill
        : guarding
            ? HeroAnimation.guard
            : melee != null
                ? HeroAnimation.melee
                : crouching
                    ? HeroAnimation.crouch
                    : walking
                        ? HeroAnimation.walk
                        : pose == SpritePose.jump
                            ? HeroAnimation.jump
                            : HeroAnimation.idle;
    final geometry = _heroFraming.geometry(hero.id, animation, src.height());
    final baseScale = height / geometry.referenceHeight;
    final double tilt = hero.y > 0
        ? (hero.facing * math.max(-0.08, math.min(0.08, hero.vy / 5000)))
            .toDouble()
        : hero.action == Move.hurt
            ? -hero.facing * 0.1
            : 0.0;

    _heroCurrent = _PoseSnapshot(
      textureKey: textureKey,
      frame: frame,
      originX: 0.5,
      originY: geometry.originY,
      scaleX: baseScale,
      scaleY: baseScale,
      flipX: hero.facing == -1,
      rotation: tilt,
    );
  }

  void _syncEnemiesVisual(double dt) {
    final ids = _brawl.enemies.map((e) => e.id).toSet();
    _enemyViews.removeWhere((id, _) => !ids.contains(id));

    for (final enemy in _brawl.enemies) {
      var view = _enemyViews[enemy.id];
      final initialKey =
          enemy.kind.isBoss ? enemy.kind.name : '${enemy.kind.name}-moves';
      view ??= _EnemyViewState(
        _PoseSnapshot(
          textureKey: initialKey,
          frame: enemy.kind.isBoss ? null : 0,
          originX: 0.5,
          originY: 1.0,
          scaleX: 1,
          scaleY: 1,
          flipX: enemy.facing == -1,
          rotation: 0,
        ),
      );
      _enemyViews[enemy.id] = view;

      final height = _enemyHeight(enemy.kind) * _fighterDrawScale;

      if (enemy.kind != EnemyKind.bocil && enemy.hp <= 0) {
        view.previous = null;
        view.fade = 0;
        final fall = enemyFallPose(enemy.kind, enemy.downTime, enemy.x, enemy.facing);
        view.current = _PoseSnapshot(
          textureKey: '${enemy.kind.name}-fall',
          frame: fall.frame,
          originX: 0.5,
          originY: ENEMY_FALL_BASELINE / ENEMY_FALL_CELL_SIZE,
          scaleX: height / ENEMY_FALL_ART_HEIGHT,
          scaleY: height / ENEMY_FALL_ART_HEIGHT,
          flipX: enemy.facing == -1,
          rotation: 0,
        );
        continue;
      }

      final pose = enemyPose(enemy, isSecondSeason: _isSecondSeason);
      final guarding = enemy.kind.isBoss && enemy.action == EnemyAction.guard;
      final melee = enemy.kind.isBoss &&
              enemy.action == EnemyAction.attack &&
              (enemy.attackKind == EnemyAttackKind.punch ||
                  enemy.attackKind == EnemyAttackKind.kick)
          ? (enemy.attackKind == EnemyAttackKind.punch
              ? MeleeMove.punch
              : MeleeMove.kick)
          : null;

      if (enemy.kind.isBoss &&
          melee != null &&
          enemy.strikeNumber != view.strikeNumber &&
          view.current.textureKey.endsWith('-cycle')) {
        view.previous = view.current.copy();
        view.fade = _STRIKE_BLEND_TIME;
      }
      view.strikeNumber = enemy.strikeNumber;
      view.fade = melee != null ? math.max(0.0, view.fade - dt) : 0.0;

      final String textureKey;
      final int? frame;
      if (enemy.cast != null) {
        textureKey = '${enemy.kind.name}-skills';
        frame = abilityFrame(enemy.cast!, enemy.actionTime);
      } else if (guarding) {
        textureKey = '${enemy.kind.name}-guard';
        frame = bossGuardFrame(enemy.actionTime);
      } else if (melee != null) {
        final side = enemy.meleeSides[melee];
        textureKey =
            '${enemy.kind.name}-${side == MeleeSide.rear ? 'rear' : melee.name}-cycle';
        frame = meleeAtlasFrame(
          melee,
          side,
          bossMelee(stageIndex, melee, side),
          enemy.actionTime,
        );
      } else if (pose.atlas) {
        textureKey = '${enemy.kind.name}-moves';
        frame = pose.frame;
      } else {
        textureKey = enemy.kind.name;
        frame = null;
      }

      final originY = enemy.cast != null
          ? WALK_BASELINE / WALK_FRAME_SIZE
          : guarding
              ? GUARD_BASELINE / GUARD_CELL_SIZE
              : melee != null
                  ? MELEE_BASELINE / MELEE_CELL_SIZE
                  : pose.atlas
                      ? 0.94
                      : 1.0;

      final breath = enemy.kind.isBoss &&
              enemy.action == EnemyAction.idle
          ? math.sin(_time * 3.2) * 0.012
          : 0.0;

      final src = _sources[textureKey]!;
      final baseArtHeight = enemy.cast != null
          ? ABILITY_ART_HEIGHT
          : guarding
              ? GUARD_ART_HEIGHT
              : melee != null
                  ? MELEE_ART_HEIGHT
                  : src.height();
      final scale =
          (height / baseArtHeight) * (pose.atlas && melee == null ? 1.13 : 1.0);
      final rotation = enemy.action == EnemyAction.hurt && !pose.hasHurtPose
          ? -enemy.facing * 0.13
          : (enemy.action == EnemyAction.attack && melee == null
              ? enemy.facing * 0.045
              : 0.0);

      view.current = _PoseSnapshot(
        textureKey: textureKey,
        frame: frame,
        originX: 0.5,
        originY: originY,
        scaleX: scale * (1 - breath / 2),
        scaleY: scale * (1 + breath),
        flipX: enemy.facing == -1,
        rotation: rotation,
      );
    }
  }

  void _drawPose(
    Canvas canvas,
    _PoseSnapshot snap,
    double x,
    double y,
    double alpha,
  ) {
    final src = _sources[snap.textureKey];
    if (src == null || alpha <= 0.001) return;
    final sprite = src.spriteAt(snap.frame ?? 0);
    final w = src.width();
    final h = src.height();
    canvas.save();
    canvas.translate(x, y);
    canvas.rotate(snap.rotation);
    canvas.scale(snap.flipX ? -snap.scaleX : snap.scaleX, snap.scaleY);
    canvas.translate(-snap.originX * w, -snap.originY * h);
    sprite.render(
      canvas,
      size: src.logicalSize,
      overridePaint: Paint()
        ..color = Color.fromRGBO(255, 255, 255, alpha.clamp(0.0, 1.0))
        ..filterQuality = FilterQuality.low,
    );
    canvas.restore();
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    if (!_loaded || size.x <= 0 || size.y <= 0) return;

    final scale = math.min(size.x / ARENA_WIDTH, size.y / ARENA_HEIGHT);
    final visW = size.x / scale;
    final visH = size.y / scale;
    final view = arenaViewport(visW, visH);

    canvas.save();
    canvas.translate(size.x / 2, size.y / 2);
    canvas.scale(scale, scale);
    canvas.translate(-ARENA_WIDTH / 2, -ARENA_HEIGHT / 2);

    // Depth 0: Stage backdrop
    final stageImg = _sources['stage']?.fullImage;
    if (stageImg != null) {
      final rect = Rect.fromCenter(
        center: Offset(ARENA_WIDTH / 2, view.backdropY),
        width: view.backdropWidth,
        height: view.backdropHeight,
      );
      canvas.drawImageRect(
        stageImg,
        Rect.fromLTWH(
            0, 0, stageImg.width.toDouble(), stageImg.height.toDouble()),
        rect,
        Paint()..filterQuality = FilterQuality.low,
      );
    }

    // Depth 1: Floor shade
    final shadeRect =
        Rect.fromLTWH(view.left, 340, visW, view.top + visH - 340);
    canvas.drawRect(
      shadeRect,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(0, shadeRect.top),
          Offset(0, shadeRect.bottom),
          [
            const Color(0xFF000000).withValues(alpha: 0.04),
            const Color(0xFF000000).withValues(alpha: 0.25),
          ],
        ),
    );

    // Depth 2: Shadows
    final hero = _brawl.hero;
    if (hero.hp <= 0) {
      final fall = heroFallPose(hero.downTime, hero.x, hero.facing);
      _drawShadow(
        canvas,
        fall.x,
        465,
        95 * fall.shadowWidth * _fighterDrawScale,
        16,
        math.max(0.16, 0.5 - hero.y / 500),
      );
    } else {
      _drawShadow(
        canvas,
        hero.x,
        465,
        95 * _fighterDrawScale,
        16,
        math.max(0.16, 0.5 - hero.y / 500),
      );
    }

    for (final enemy in _brawl.enemies) {
      if (enemy.kind != EnemyKind.bocil && enemy.hp <= 0) {
        final fall =
            enemyFallPose(enemy.kind, enemy.downTime, enemy.x, enemy.facing);
        final alpha = enemy.kind.isBoss
            ? 1.0
            : math.max(0.42, 1.0 - math.max(0.0, enemy.downTime - 0.7) * 0.8);
        _drawShadow(
          canvas,
          fall.x,
          463,
          _enemyShadowWidth(enemy.kind) * fall.shadowWidth * _fighterDrawScale,
          14 * 0.8,
          0.5 * alpha,
        );
      } else {
        final escapeAlpha = math.max(
          0.0,
          1.0 -
              math.max(0.0, enemy.actionTime - BOCIL_STARTLE_TIME) /
                  (0.8 - BOCIL_STARTLE_TIME),
        );
        _drawShadow(
          canvas,
          enemy.x,
          465,
          _enemyShadowWidth(enemy.kind) * _fighterDrawScale,
          14,
          enemy.fleeing ? 0.35 * escapeAlpha : 0.5,
        );
      }
    }

    // Depth 3: Boss warning box
    BrawlEnemy? activeBoss;
    for (final e in _brawl.enemies) {
      if (e.kind.isBoss && e.hp > 0) {
        activeBoss = e;
        break;
      }
    }
    if (activeBoss != null &&
        activeBoss.cast != null &&
        !activeBoss.cast!.released) {
      final cast = activeBoss.cast!;
      final fill =
          ((cast.duration - activeBoss.actionTime) / cast.windup).clamp(0.0, 1.0);
      final warnColor = Color(
        cast.move == AbilityId.ultimate ? 0xFFFF7F70 : bosses[stageIndex].color,
      );
      if (usesEncounterEffect(stageIndex, activeBoss.kind)) {
        final shape = bossSkillFor(stageIndex, activeBoss.kind, cast.move).shape;
        final effectColor = activeBoss.kind == EnemyKind.miniBoss
            ? warnColor
            : encounterEffectColor(bosses[stageIndex].elementType);
        drawEncounterWarning(canvas, cast, shape, effectColor, fill);
      } else {
        final left = math.max(0.0, cast.center - cast.radius);
        final width = math.min(ARENA_WIDTH, cast.center + cast.radius) - left;
        final warning = Rect.fromLTWH(left, 440, width, 28);
        canvas.drawRect(
          warning,
          Paint()..color = warnColor.withValues(alpha: 0.16),
        );
        canvas.drawRect(
          Rect.fromLTWH(left, 461, width * fill, 7),
          Paint()..color = warnColor.withValues(alpha: 0.64),
        );
        canvas.drawRect(
          warning,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..color = warnColor.withValues(alpha: 0.92),
        );
      }
    }

    // Depth 3.9 - 4: Enemies
    for (final enemy in _brawl.enemies) {
      final viewState = _enemyViews[enemy.id];
      if (viewState == null) continue;

      if (enemy.kind != EnemyKind.bocil && enemy.hp <= 0) {
        final fall =
            enemyFallPose(enemy.kind, enemy.downTime, enemy.x, enemy.facing);
        final alpha = enemy.kind.isBoss
            ? 1.0
            : math.max(0.42, 1.0 - math.max(0.0, enemy.downTime - 0.7) * 0.8);
        _drawPose(canvas, viewState.current, fall.x, ARENA_FLOOR, alpha);
        continue;
      }

      final melee = enemy.kind.isBoss &&
              enemy.action == EnemyAction.attack &&
              (enemy.attackKind == EnemyAttackKind.punch ||
                  enemy.attackKind == EnemyAttackKind.kick)
          ? enemy.attackKind
          : null;
      final thrust = enemy.action == EnemyAction.attack &&
              enemy.cast == null &&
              melee == null
          ? math.sin((1 - enemy.actionTime / 0.42) * math.pi) *
              (enemy.attackKind == EnemyAttackKind.kick ? 12 : 8)
          : 0.0;
      final drawX = enemy.x + enemy.facing * thrust;

      final escapeAlpha = math.max(
        0.0,
        1.0 -
            math.max(0.0, enemy.actionTime - BOCIL_STARTLE_TIME) /
                (0.8 - BOCIL_STARTLE_TIME),
      );
      final blendAlpha = 0.65 * viewState.fade / _STRIKE_BLEND_TIME;
      if (viewState.previous != null && blendAlpha > 0.001) {
        _drawPose(canvas, viewState.previous!, drawX, ARENA_FLOOR, blendAlpha);
      }
      final mainAlpha =
          (enemy.fleeing ? escapeAlpha : (enemy.hitFlash > 0 ? 0.65 : 1.0)) *
              (1 - blendAlpha);
      _drawPose(canvas, viewState.current, drawX, ARENA_FLOOR, mainAlpha);
    }

    // Depth 4.9 - 5: Hero
    if (_heroCurrent != null) {
      if (hero.hp <= 0) {
        final fall = heroFallPose(hero.downTime, hero.x, hero.facing);
        _drawPose(canvas, _heroCurrent!, fall.x, ARENA_FLOOR - hero.y, 1.0);
      } else {
        final fade =
            _heroFadeDuration > 0 ? (_heroFade / _heroFadeDuration) : 0.0;
        const fadeStrength = 0.65;
        final heroY = ARENA_FLOOR - hero.y;
        if (_heroPrevious != null && fade > 0.001) {
          _drawPose(
              canvas, _heroPrevious!, hero.x, heroY, fade * fadeStrength);
        }
        final blink = hero.invulnerableTime > 0
            ? 0.7 + (math.sin(_time * 35)).abs() * 0.3
            : 1.0;
        _drawPose(
          canvas,
          _heroCurrent!,
          hero.x,
          heroY,
          blink * (1 - fade * fadeStrength),
        );
      }
    }

    // Depth 8: Enemy HP bars
    for (final enemy in _brawl.enemies) {
      if (enemy.hp > 0 && !enemy.fleeing) {
        final barW = switch (enemy.kind) {
          EnemyKind.boss => 112.0,
          EnemyKind.miniBoss => 94.0,
          _ => 68.0,
        };
        final baseBarY = switch (enemy.kind) {
          EnemyKind.boss || EnemyKind.miniBoss =>
            ARENA_FLOOR - _enemyHeight(enemy.kind) - 21,
          EnemyKind.bocil => _isSecondSeason ? 293.0 : 333.0,
          EnemyKind.preman => 286.0,
        };
        final barY = ARENA_FLOOR - (ARENA_FLOOR - baseBarY) * _fighterDrawScale;
        canvas.drawRect(
          Rect.fromLTWH(enemy.x - barW / 2 - 2, barY - 2, barW + 4, 9),
          Paint()..color = const Color(0xFF101821).withValues(alpha: 0.85),
        );
        final fillColor = Color(
          enemy.kind.isBoss
              ? bosses[stageIndex].color
              : enemy.kind == EnemyKind.bocil
                  ? 0xFFF2DF85
                  : 0xFFD47A62,
        );
        canvas.drawRect(
          Rect.fromLTWH(
              enemy.x - barW / 2, barY, barW * (enemy.hp / enemy.maxHp), 5),
          Paint()..color = fillColor,
        );
      }
    }

    // Depth 6, 11, 12, 16: VFX
    for (final vfx in _vfxList) {
      vfx.render(canvas);
    }

    // Depth 13: Boss cue text
    if (activeBoss?.cast case final cast?) {
      final cueText = bossSkillFor(stageIndex, activeBoss!.kind, cast.move).name;
      _drawOutlinedText(
        canvas,
        text: cueText,
        x: 480,
        y: 218,
        fontSize: 19,
        color: const Color(0xFFFFF0C9),
        strokeColor: const Color(0xFF131923),
        strokeWidth: 5,
      );
    }

    // Depth 20: Wave banner
    if (_bannerAge < _bannerDuration) {
      double alpha = 1.0;
      double textScale = 1.0;
      if (_bannerPop) {
        final t = (_bannerAge / _bannerDuration).clamp(0.0, 1.0);
        textScale = 0.8 + 0.2 * math.min(1.0, t * 2.5);
        alpha = 1.0 - t;
      } else {
        if (_bannerAge > 0.9) {
          alpha = (1.0 - (_bannerAge - 0.9) / 0.36).clamp(0.0, 1.0);
        }
      }
      if (alpha > 0.01) {
        canvas.save();
        canvas.translate(480, 166);
        canvas.scale(textScale, textScale);
        _drawOutlinedText(
          canvas,
          text: _bannerText,
          x: 0,
          y: 0,
          fontSize: 25,
          color: const Color(0xFFFFF5D9).withValues(alpha: alpha),
          strokeColor: const Color(0xFF15202A).withValues(alpha: alpha),
          strokeWidth: 6,
        );
        canvas.restore();
      }
    }

    canvas.restore();
  }

  void _drawShadow(
    Canvas canvas,
    double x,
    double y,
    double width,
    double height,
    double alpha,
  ) {
    canvas.drawOval(
      Rect.fromCenter(center: Offset(x, y), width: width, height: height),
      Paint()..color = const Color(0xFF05070B).withValues(alpha: alpha),
    );
  }
}
