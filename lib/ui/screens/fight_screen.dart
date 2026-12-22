import 'dart:math' as math;
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../game/engine/abilities.dart';
import '../../game/engine/data.dart';
import '../../game/engine/encounters.dart';
import '../../game/engine/input_hub.dart';
import '../../game/engine/story.dart';
import '../../game/engine/types.dart';
import '../../game/flame/arena_game.dart';
import '../theme.dart';
import '../widgets/arcade_shapes.dart';
import '../widgets/buttons.dart';
import 'story_view.dart';

class FightScreen extends StatefulWidget {
  final FighterId player;
  final int stageIndex;
  final Difficulty difficulty;
  final bool muted;
  final bool hapticsEnabled;
  final bool externalPaused;
  final VoidCallback onToggleMute;
  final VoidCallback onLeaveToMap;
  final void Function(BrawlEvent event, FighterId fighter) onAudioEvent;
  final void Function(bool won, int wave) onFinish;
  final ValueChanged<bool> onDialogueChanged;
  final ValueChanged<bool> onPausedChanged;

  const FightScreen({
    super.key,
    required this.player,
    required this.stageIndex,
    required this.difficulty,
    required this.muted,
    required this.hapticsEnabled,
    required this.externalPaused,
    required this.onToggleMute,
    required this.onLeaveToMap,
    required this.onAudioEvent,
    required this.onFinish,
    required this.onDialogueChanged,
    required this.onPausedChanged,
  });

  @override
  State<FightScreen> createState() => _FightScreenState();
}

class _FightScreenState extends State<FightScreen> {
  final InputHub _inputHub = InputHub();
  late final TembungArenaGame _game;
  late final Widget _arena;

  BrawlState? _snapshot;
  bool _ready = false;
  bool _paused = false;
  bool _dialogueOpen = false;
  int _dialogueWave = 0;
  int _dialogueLine = 0;
  int _continueToken = 0;

  @override
  void initState() {
    super.initState();
    _game = TembungArenaGame(
      player: widget.player,
      stageIndex: widget.stageIndex,
      difficulty: widget.difficulty,
      inputHub: _inputHub,
      isPaused: () => _paused || widget.externalPaused,
      getContinueToken: () => _continueToken,
      onSnapshot: _handleSnapshot,
      onEvent: _handleEvent,
      onFinish: widget.onFinish,
      onReady: () {
        if (mounted) setState(() => _ready = true);
      },
    );
    _arena = GameWidget(game: _game);
  }

  @override
  void didUpdateWidget(covariant FightScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if ((widget.externalPaused || _paused || _dialogueOpen) &&
        !oldWidget.externalPaused) {
      _inputHub.releaseAll();
    }
  }

  void _handleSnapshot(BrawlState state) {
    if (!mounted) return;
    if (state.phase == BrawlPhase.dialogue && _dialogueWave != state.wave) {
      _dialogueWave = state.wave;
      _dialogueLine = 0;
      _dialogueOpen = true;
      _inputHub.releaseAll();
      widget.onDialogueChanged(true);
    }
    setState(() {
      _snapshot = state;
    });
  }

  void _handleEvent(BrawlEvent event, FighterId fighter) {
    widget.onAudioEvent(event, fighter);
    if (!widget.hapticsEnabled) return;
    if (event.type == BrawlEventType.ko || event.finisher != null) {
      HapticFeedback.mediumImpact();
    } else if (event.type == BrawlEventType.hit ||
        event.type == BrawlEventType.guard) {
      HapticFeedback.lightImpact();
    }
  }

  void _setPaused(bool value) {
    if (_dialogueOpen) return;
    _inputHub.releaseAll();
    setState(() => _paused = value);
    widget.onPausedChanged(value);
  }

  void _advanceDialogue(StoryScene scene) {
    if (_dialogueLine < scene.lines.length - 1) {
      setState(() => _dialogueLine++);
    } else {
      _closeDialogue();
    }
  }

  void _closeDialogue() {
    setState(() {
      _dialogueOpen = false;
      _continueToken++;
    });
    widget.onDialogueChanged(false);
  }

  @override
  void dispose() {
    _inputHub.releaseAll();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final stage = stages[widget.stageIndex];
    final fighter = fighters[widget.player]!;
    final boss = bosses[widget.stageIndex];
    final snap = _snapshot;
    final controlsLocked = _paused || _dialogueOpen || widget.externalPaused;

    final alive = snap?.enemies.where((e) => e.hp > 0).length ?? 0;
    final activeBoss = snap?.enemies
        .cast<BrawlEnemy?>()
        .firstWhere((e) => e?.kind.isBoss == true, orElse: () => null);
    final cast = activeBoss?.cast;
    final bossCharge = cast != null && activeBoss!.hp > 0
        ? math.min(
            100.0,
            (cast.duration - activeBoss.actionTime) / cast.windup * 100.0,
          )
        : 0.0;
    final bossStatus = activeBoss?.hp == 0
        ? 'Tumbang'
        : cast != null
            ? bossSkillFor(widget.stageIndex, activeBoss!.kind, cast.move).name
            : activeBoss?.action == EnemyAction.guard
                ? 'Menangkis'
                : activeBoss?.kind == EnemyKind.miniBoss
                    ? '${miniBosses[widget.stageIndex].element} · Satu jurus andalan'
                    : 'Tiga skill dan satu ultimate';

    StoryScene? waveScene;
    if (_dialogueOpen && snap?.phase == BrawlPhase.dialogue) {
      final waveBeat = switch (snap?.wave) {
        1 => StoryBeat.afterWave1,
        2 => StoryBeat.afterWave2,
        3 => StoryBeat.miniBossEntrance,
        _ => StoryBeat.bossEntrance,
      };
      waveScene = getStoryScene(widget.stageIndex, widget.player, waveBeat);
    }

    return Scaffold(
      backgroundColor: AppColors.inkDeep,
      body: Stack(
        fit: StackFit.expand,
        children: [
          _arena,
          if (!_ready)
            Container(
              color: AppColors.inkDeep,
              alignment: Alignment.center,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(color: AppColors.gold),
                  const SizedBox(height: 12),
                  Text(
                    'MEMUAT ARENA ${stage.name.toUpperCase()}…',
                    style: AppText.eyebrow,
                  ),
                ],
              ),
            ),
          SafeArea(
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Top HUD + Topline
                Positioned(
                  top: 6,
                  left: 10,
                  right: 10,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _FightTopline(
                        stageName: stage.name,
                        muted: widget.muted,
                        paused: _paused,
                        dialogueOpen: _dialogueOpen,
                        onBack: widget.onLeaveToMap,
                        onToggleMute: widget.onToggleMute,
                        onTogglePause: () => _setPaused(!_paused),
                      ),
                      if (snap != null) ...[
                        const SizedBox(height: 6),
                        _FightHud(
                          snap: snap,
                          fighter: fighter,
                          boss: boss,
                          alive: alive,
                          activeBoss: activeBoss,
                          bossCharge: bossCharge,
                          bossStatus: bossStatus,
                        ),
                      ],
                    ],
                  ),
                ),
                // Multi-touch Controls
                if (_ready)
                  Positioned(
                    left: 10,
                    right: 10,
                    bottom: 6,
                    child: IgnorePointer(
                      ignoring: controlsLocked,
                      child: AnimatedOpacity(
                        opacity: controlsLocked ? 0.35 : 1.0,
                        duration: const Duration(milliseconds: 120),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            _TouchDpad(inputHub: _inputHub),
                            FightRightActionPad(
                              inputHub: _inputHub,
                              fighter: fighter,
                              hero: snap?.hero,
                              onTapSkill: (btn) => _inputHub.tapButton(btn),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (_paused && !_dialogueOpen)
            Container(
              color: const Color(0xDF111922),
              alignment: Alignment.center,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('JEDA', style: AppText.eyebrow),
                  const SizedBox(height: 4),
                  Text('Tarik napas.', style: AppText.display(46)),
                  const SizedBox(height: 16),
                  ArcadePrimaryButton(
                    label: 'Lanjut',
                    onPressed: () => _setPaused(false),
                  ),
                  const SizedBox(height: 10),
                  ArcadeSecondaryButton(
                    label: 'Keluar arena',
                    onPressed: widget.onLeaveToMap,
                  ),
                ],
              ),
            ),
          if (waveScene != null)
            StoryView(
              scene: waveScene,
              lineIndex: _dialogueLine,
              overlay: true,
              onNext: () => _advanceDialogue(waveScene!),
              onSkip: _closeDialogue,
            ),
        ],
      ),
    );
  }
}

class _FightTopline extends StatelessWidget {
  final String stageName;
  final bool muted;
  final bool paused;
  final bool dialogueOpen;
  final VoidCallback onBack;
  final VoidCallback onToggleMute;
  final VoidCallback onTogglePause;

  const _FightTopline({
    required this.stageName,
    required this.muted,
    required this.paused,
    required this.dialogueOpen,
    required this.onBack,
    required this.onToggleMute,
    required this.onTogglePause,
  });

  @override
  Widget build(BuildContext context) {
    final controlColor =
        dialogueOpen ? AppColors.muted : AppColors.paperWarm;
    return Row(
      children: [
        _MiniHudButton(
          onTap: onBack,
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ArcadeArrow(
                direction: ArcadeArrowDirection.left,
                size: 12,
                color: AppColors.paperWarm,
                strokeWidth: 1.9,
              ),
              SizedBox(width: 6),
              Text(
                'Peta',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: AppColors.paperWarm,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              color: const Color(0xAA101319),
              child: Text(
                stageName.toUpperCase(),
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.8,
                  color: AppColors.paperWarm,
                ),
              ),
            ),
          ),
        ),
        _MiniHudButton(
          onTap: onToggleMute,
          child: Icon(
            muted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
            size: 17,
            color: AppColors.paperWarm,
          ),
        ),
        const SizedBox(width: 6),
        _MiniHudButton(
          onTap: dialogueOpen ? null : onTogglePause,
          child: Icon(
            paused ? Icons.play_arrow_rounded : Icons.pause_rounded,
            size: 17,
            color: controlColor,
          ),
        ),
      ],
    );
  }
}

class _MiniHudButton extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;

  const _MiniHudButton({required this.child, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xBD14181E),
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minWidth: 40, minHeight: 34),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
          ),
          alignment: Alignment.center,
          child: child,
        ),
      ),
    );
  }
}

class _FightHud extends StatelessWidget {
  final BrawlState snap;
  final FighterDefinition fighter;
  final BossDefinition boss;
  final int alive;
  final BrawlEnemy? activeBoss;
  final double bossCharge;
  final String bossStatus;

  const _FightHud({
    required this.snap,
    required this.fighter,
    required this.boss,
    required this.alive,
    required this.activeBoss,
    required this.bossCharge,
    required this.bossStatus,
  });

  @override
  Widget build(BuildContext context) {
    final isSecondSeason = snap.stageIndex >= firstSeasonStageCount;
    final crewLabel = isSecondSeason ? 'Penjaga & kurir' : 'Preman & bocil';
    final crewHint = isSecondSeason
        ? 'Kurir kabur setelah HP-nya habis'
        : 'Bocil usil kabur setelah tertangkap';
    final heroHpRatio = (snap.hero.hp / snap.hero.maxHp).clamp(0.0, 1.0);
    final enemyHp = snap.enemies.fold(0, (total, enemy) => total + enemy.hp);
    final enemyMaxHp = snap.enemies.fold(0, (total, enemy) => total + enemy.maxHp);
    final enemyHpRatio = enemyMaxHp == 0 ? 0.0 : enemyHp / enemyMaxHp;
    final enemyMeterRatio = (activeBoss != null
            ? bossCharge / 100.0
            : snap.wave / mainBossWave)
        .clamp(0.0, 1.0);
    final enemyLabel = switch (activeBoss?.kind) {
      EnemyKind.boss => boss.element,
      EnemyKind.miniBoss => 'Mini-bos',
      _ => crewLabel,
    };

    return IgnorePointer(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      fighter.name.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w900,
                        color: AppColors.paper,
                        shadows: [Shadow(color: Colors.black, blurRadius: 3)],
                      ),
                    ),
                    Text(
                      fighter.element.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: AppColors.gold,
                        shadows: [Shadow(color: Colors.black, blurRadius: 3)],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                _HudBar(
                  ratio: heroHpRatio,
                  color: AppColors.hpGreen,
                  height: 11,
                  alignRight: false,
                ),
              ],
            ),
          ),
          SizedBox(
            width: 118,
            child: Column(
              children: [
                Text(
                  'GELOMBANG ${snap.wave} / $mainBossWave',
                  style: const TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.0,
                    color: AppColors.paper,
                    shadows: [Shadow(color: Colors.black, blurRadius: 3)],
                  ),
                ),
                Text(
                  '$alive',
                  style: AppText.display(28, color: AppColors.paper),
                ),
                const Text(
                  'MUSUH TERSISA',
                  style: TextStyle(
                    fontSize: 8.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.9,
                    color: AppColors.paper,
                    shadows: [Shadow(color: Colors.black, blurRadius: 3)],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      enemyLabel.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.gold,
                        shadows: [Shadow(color: Colors.black, blurRadius: 3)],
                      ),
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        (activeBoss?.name ?? 'Gerombolan').toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w900,
                          color: AppColors.paper,
                          shadows: [Shadow(color: Colors.black, blurRadius: 3)],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                _HudBar(
                  ratio: enemyHpRatio,
                  color: AppColors.hpGreen,
                  height: 11,
                  alignRight: true,
                ),
                const SizedBox(height: 3),
                _HudBar(
                  ratio: enemyMeterRatio,
                  color: AppColors.meterAmber,
                  height: 7,
                  alignRight: true,
                ),
                const SizedBox(height: 3),
                Text(
                  activeBoss != null ? bossStatus : crewHint,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 9.5,
                    color: Colors.white,
                    shadows: [Shadow(color: Colors.black, blurRadius: 3)],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HudBar extends StatelessWidget {
  final double ratio;
  final Color color;
  final double height;
  final bool alignRight;

  const _HudBar({
    required this.ratio,
    required this.color,
    required this.height,
    required this.alignRight,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: const Color(0xD90C1015),
        border: Border.all(color: Colors.white.withValues(alpha: 0.55), width: 1.5),
      ),
      child: Align(
        alignment: alignRight ? Alignment.centerRight : Alignment.centerLeft,
        child: FractionallySizedBox(
          widthFactor: ratio.clamp(0.0, 1.0),
          heightFactor: 1,
          child: ColoredBox(color: color),
        ),
      ),
    );
  }
}

class _TouchDpad extends StatelessWidget {
  final InputHub inputHub;

  const _TouchDpad({required this.inputHub});

  @override
  Widget build(BuildContext context) {
    const double cell = 44;
    return Container(
      width: cell * 3 + 8,
      height: cell * 3 + 8,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            const Color(0xE8151A24),
            const Color(0x5C151A24),
            Colors.transparent,
          ],
          stops: const [0.37, 0.68, 0.72],
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _HoldControlButton(
            width: cell,
            height: cell,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(9),
              bottom: Radius.circular(4),
            ),
            onHoldChanged: (down) => inputHub.setButton(TouchButton.up, down),
            child: Builder(
              builder: (context) => DpadTriangle(
                direction: DpadDirection.up,
                size: 13,
                color: IconTheme.of(context).color ?? AppColors.paperWarm,
              ),
            ),
          ),
          const SizedBox(height: 3),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _HoldControlButton(
                width: cell,
                height: cell,
                borderRadius: const BorderRadius.horizontal(
                  left: Radius.circular(9),
                  right: Radius.circular(4),
                ),
                onHoldChanged: (down) =>
                    inputHub.setButton(TouchButton.left, down),
                child: Builder(
                  builder: (context) => DpadTriangle(
                    direction: DpadDirection.left,
                    size: 13,
                    color: IconTheme.of(context).color ?? AppColors.paperWarm,
                  ),
                ),
              ),
              const SizedBox(width: cell),
              _HoldControlButton(
                width: cell,
                height: cell,
                borderRadius: const BorderRadius.horizontal(
                  left: Radius.circular(4),
                  right: Radius.circular(9),
                ),
                onHoldChanged: (down) =>
                    inputHub.setButton(TouchButton.right, down),
                child: Builder(
                  builder: (context) => DpadTriangle(
                    direction: DpadDirection.right,
                    size: 13,
                    color: IconTheme.of(context).color ?? AppColors.paperWarm,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          _HoldControlButton(
            width: cell,
            height: cell,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(4),
              bottom: Radius.circular(9),
            ),
            onHoldChanged: (down) =>
                inputHub.setButton(TouchButton.down, down),
            child: Builder(
              builder: (context) => DpadTriangle(
                direction: DpadDirection.down,
                size: 13,
                color: IconTheme.of(context).color ?? AppColors.paperWarm,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class FightRightActionPad extends StatelessWidget {
  final InputHub inputHub;
  final FighterDefinition fighter;
  final BrawlHero? hero;
  final ValueChanged<TouchButton> onTapSkill;

  const FightRightActionPad({
    super.key,
    required this.inputHub,
    required this.fighter,
    required this.hero,
    required this.onTapSkill,
  });

  static const double baseWidth = 218.0;
  static const double baseHeight = 192.0;

  static const Map<AbilityId, TouchButton> _buttonForAbility = {
    AbilityId.special1: TouchButton.special1,
    AbilityId.special2: TouchButton.special2,
    AbilityId.special3: TouchButton.special3,
    AbilityId.ultimate: TouchButton.ultimate,
  };

  static const Map<AbilityId, _SkillArcPlacement> _arcPlacements = {
    AbilityId.special1: _SkillArcPlacement(
      right: 154,
      bottom: 4,
      diameter: 58,
      tag: 'S1',
    ),
    AbilityId.special2: _SkillArcPlacement(
      right: 124,
      bottom: 68,
      diameter: 58,
      tag: 'S2',
    ),
    AbilityId.special3: _SkillArcPlacement(
      right: 74,
      bottom: 120,
      diameter: 58,
      tag: 'S3',
    ),
    AbilityId.ultimate: _SkillArcPlacement(
      right: 4,
      bottom: 126,
      diameter: 62,
      tag: 'ULT',
    ),
  };

  @override
  Widget build(BuildContext context) {
    final mqSize = MediaQuery.sizeOf(context);
    final mqPadding = MediaQuery.paddingOf(context);
    final usableWidth =
        math.max(0.0, mqSize.width - mqPadding.left - mqPadding.right);
    final usableHeight =
        math.max(0.0, mqSize.height - mqPadding.top - mqPadding.bottom);

    final availWidth = math.max(120.0, usableWidth - 140.0 - 20.0 - 16.0);
    final availHeight = math.max(120.0, usableHeight - 114.0);
    final scale = math
        .min(1.0, math.min(availWidth / baseWidth, availHeight / baseHeight))
        .clamp(0.76, 1.0);

    final meter = hero?.meter ?? 0;
    final accent = Color(fighter.accentRgb);

    return SizedBox(
      width: baseWidth * scale,
      height: baseHeight * scale,
      child: FittedBox(
        fit: BoxFit.contain,
        child: SizedBox(
          width: baseWidth,
          height: baseHeight,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                right: 2,
                bottom: 2,
                child: _HoldControlButton(
                  key: const Key('btn_kick'),
                  width: 68,
                  height: 52,
                  borderRadius: BorderRadius.circular(26),
                  borderColor: const Color(0xFFF18A72),
                  onHoldChanged: (down) =>
                      inputHub.setButton(TouchButton.kick, down),
                  child: const Text(
                    'Tendang',
                    style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800),
                  ),
                ),
              ),
              Positioned(
                right: 78,
                bottom: 2,
                child: _HoldControlButton(
                  key: const Key('btn_punch'),
                  width: 66,
                  height: 52,
                  borderRadius: BorderRadius.circular(26),
                  borderColor: const Color(0xFFF4B373),
                  onHoldChanged: (down) =>
                      inputHub.setButton(TouchButton.punch, down),
                  child: const Text(
                    'Pukul',
                    style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800),
                  ),
                ),
              ),
              Positioned(
                right: 34,
                bottom: 62,
                child: _HoldControlButton(
                  key: const Key('btn_guard'),
                  width: 78,
                  height: 44,
                  borderRadius: BorderRadius.circular(22),
                  onHoldChanged: (down) =>
                      inputHub.setButton(TouchButton.guard, down),
                  child: const Text(
                    'Tahan',
                    style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800),
                  ),
                ),
              ),
              for (int index = 0; index < abilityIds.length; index++)
                Builder(builder: (context) {
                  final move = abilityIds[index];
                  final placement = _arcPlacements[move]!;
                  final ultimate = move == AbilityId.ultimate;
                  final spec = fighter.ability(move);
                  final remaining =
                      ultimate ? 0.0 : (hero?.cooldowns[index] ?? 0.0);
                  final ready = hero != null &&
                      (ultimate ? meter >= 100 : remaining == 0);
                  final charge = ultimate
                      ? (meter / 100.0).clamp(0.0, 1.0)
                      : (1.0 - remaining / spec.cooldown).clamp(0.0, 1.0);
                  final status = hero == null
                      ? '...'
                      : ready
                          ? 'Siap'
                          : ultimate
                              ? '${meter.floor()}%'
                              : '${remaining.ceil()}s';
                  final tone = ultimate ? const Color(0xFFFFD46D) : accent;

                  return Positioned(
                    right: placement.right,
                    bottom: placement.bottom,
                    child: _SkillArcButton(
                      key: Key('skill_button_${move.name}'),
                      diameter: placement.diameter,
                      tag: placement.tag,
                      label: spec.name,
                      status: status,
                      semanticsLabel:
                          '${ultimate ? 'Ultimate' : 'Skill ${index + 1}'} ${spec.name} $status',
                      charge: charge,
                      tone: tone,
                      ready: ready,
                      ultimate: ultimate,
                      onTap: () => onTapSkill(_buttonForAbility[move]!),
                    ),
                  );
                }),
            ],
          ),
        ),
      ),
    );
  }
}

class _SkillArcPlacement {
  final double right;
  final double bottom;
  final double diameter;
  final String tag;

  const _SkillArcPlacement({
    required this.right,
    required this.bottom,
    required this.diameter,
    required this.tag,
  });
}

class _HoldControlButton extends StatefulWidget {
  final double width;
  final double height;
  final BorderRadius borderRadius;
  final Color borderColor;
  final ValueChanged<bool> onHoldChanged;
  final Widget child;

  const _HoldControlButton({
    super.key,
    required this.width,
    required this.height,
    required this.borderRadius,
    this.borderColor = const Color(0xFFABB6C5),
    required this.onHoldChanged,
    required this.child,
  });

  @override
  State<_HoldControlButton> createState() => _HoldControlButtonState();
}

class _HoldControlButtonState extends State<_HoldControlButton> {
  final Set<int> _pointers = <int>{};

  void _addPointer(int pointer) {
    final wasEmpty = _pointers.isEmpty;
    _pointers.add(pointer);
    if (wasEmpty) {
      setState(() {});
      widget.onHoldChanged(true);
    }
  }

  void _removePointer(int pointer) {
    if (_pointers.remove(pointer) && _pointers.isEmpty) {
      if (mounted) setState(() {});
      widget.onHoldChanged(false);
    }
  }

  @override
  void dispose() {
    if (_pointers.isNotEmpty) {
      _pointers.clear();
      widget.onHoldChanged(false);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pressed = _pointers.isNotEmpty;
    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: (e) => _addPointer(e.pointer),
      onPointerUp: (e) => _removePointer(e.pointer),
      onPointerCancel: (e) => _removePointer(e.pointer),
      child: Container(
        width: widget.width,
        height: widget.height,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: pressed ? const Color(0xFFFFD08D) : const Color(0xE0242C3A),
          borderRadius: widget.borderRadius,
          border: Border.all(
            color: pressed ? const Color(0xFFFFD08D) : widget.borderColor,
            width: 1.3,
          ),
          boxShadow: const [
            BoxShadow(color: Color(0x99000000), offset: Offset(0, 2), blurRadius: 4),
          ],
        ),
        child: IconTheme(
          data: IconThemeData(
            color: pressed ? const Color(0xFF17120E) : AppColors.paperWarm,
          ),
          child: DefaultTextStyle(
            style: TextStyle(
              color: pressed ? const Color(0xFF17120E) : AppColors.paperWarm,
              fontWeight: FontWeight.w800,
            ),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

class _SkillArcButton extends StatefulWidget {
  final double diameter;
  final String tag;
  final String label;
  final String status;
  final String semanticsLabel;
  final double charge;
  final Color tone;
  final bool ready;
  final bool ultimate;
  final VoidCallback onTap;

  const _SkillArcButton({
    super.key,
    required this.diameter,
    required this.tag,
    required this.label,
    required this.status,
    required this.semanticsLabel,
    required this.charge,
    required this.tone,
    required this.ready,
    required this.ultimate,
    required this.onTap,
  });

  @override
  State<_SkillArcButton> createState() => _SkillArcButtonState();
}

class _SkillArcButtonState extends State<_SkillArcButton> {
  final Set<int> _pointers = <int>{};

  void _addPointer(int pointer) {
    final wasEmpty = _pointers.isEmpty;
    _pointers.add(pointer);
    if (wasEmpty && widget.ready) {
      setState(() {});
      widget.onTap();
    } else if (wasEmpty) {
      setState(() {});
    }
  }

  void _removePointer(int pointer) {
    if (_pointers.remove(pointer) && _pointers.isEmpty && mounted) {
      setState(() {});
    }
  }

  @override
  void didUpdateWidget(covariant _SkillArcButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.ready && _pointers.isNotEmpty) {
      _pointers.clear();
    }
  }

  @override
  void dispose() {
    _pointers.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pressed = widget.ready && _pointers.isNotEmpty;
    const darkInk = Color(0xFF17120E);
    final fillColor = pressed
        ? const Color(0xFFFFD08D)
        : widget.ready
            ? const Color(0xEB1B232E)
            : const Color(0xCC131820);

    return Semantics(
      button: true,
      enabled: widget.ready,
      label: widget.semanticsLabel,
      child: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: (e) => _addPointer(e.pointer),
        onPointerUp: (e) => _removePointer(e.pointer),
        onPointerCancel: (e) => _removePointer(e.pointer),
        child: Container(
          width: widget.diameter,
          height: widget.diameter,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: fillColor,
            boxShadow: const [
              BoxShadow(
                color: Color(0x99000000),
                offset: Offset(0, 2),
                blurRadius: 4,
              ),
            ],
          ),
          child: CustomPaint(
            painter: _SkillRingPainter(
              progress: widget.charge,
              color: widget.tone,
              ready: widget.ready,
              pressed: pressed,
              strokeWidth: widget.ultimate ? 3.0 : 2.5,
            ),
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    widget.tag,
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 8,
                      height: 1.05,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.6,
                      color: pressed
                          ? darkInk
                          : widget.ready
                              ? widget.tone
                              : AppColors.muted,
                    ),
                  ),
                  const SizedBox(height: 1),
                  if (widget.ready)
                    Text(
                      widget.label,
                      maxLines: 2,
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: widget.ultimate ? 8.5 : 8.2,
                        height: 1.05,
                        fontWeight: FontWeight.w800,
                        color: pressed ? darkInk : AppColors.paperWarm,
                      ),
                    )
                  else ...[
                    Text(
                      widget.status,
                      maxLines: 1,
                      style: const TextStyle(
                        fontSize: 12,
                        height: 1.05,
                        fontWeight: FontWeight.w900,
                        color: AppColors.paperWarm,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      widget.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 7.2,
                        height: 1.05,
                        fontWeight: FontWeight.w700,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SkillRingPainter extends CustomPainter {
  final double progress;
  final Color color;
  final bool ready;
  final bool pressed;
  final double strokeWidth;

  const _SkillRingPainter({
    required this.progress,
    required this.color,
    required this.ready,
    required this.pressed,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final trackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..color = Colors.white.withValues(alpha: 0.18);
    canvas.drawCircle(center, radius, trackPaint);

    final sweep = ready ? 2 * math.pi : 2 * math.pi * progress.clamp(0.0, 1.0);
    if (sweep <= 0) return;

    final arcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..color = pressed
          ? const Color(0xFFFFD08D)
          : ready
              ? color
              : color.withValues(alpha: 0.85);
    canvas.drawArc(rect, -math.pi / 2, sweep, false, arcPaint);
  }

  @override
  bool shouldRepaint(covariant _SkillRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.color != color ||
        oldDelegate.ready != ready ||
        oldDelegate.pressed != pressed ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
