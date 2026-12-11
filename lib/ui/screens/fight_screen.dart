import 'dart:math' as math;
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../game/engine/abilities.dart';
import '../../game/engine/data.dart';
import '../../game/engine/input_hub.dart';
import '../../game/engine/story.dart';
import '../../game/engine/types.dart';
import '../../game/flame/arena_game.dart';
import '../theme.dart';
import '../widgets/arcade_shapes.dart';
import '../widgets/buttons.dart';
import '../widgets/combo_guide.dart';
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
  final ValueChanged<bool> onFinish;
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
        .firstWhere((e) => e?.kind == EnemyKind.boss, orElse: () => null);
    final bossCharge = activeBoss?.cast != null && activeBoss!.hp > 0
        ? math.min(
            100.0,
            (activeBoss.cast!.duration - activeBoss.actionTime) /
                activeBoss.cast!.windup *
                100.0,
          )
        : 0.0;
    final bossStatus = activeBoss?.hp == 0
        ? 'Tumbang'
        : activeBoss?.cast != null
            ? bossSkills[widget.stageIndex][activeBoss!.cast!.move]!.name
            : activeBoss?.action == EnemyAction.guard
                ? 'Menangkis'
                : 'Tiga skill dan satu ultimate';

    final waveBeat = snap?.wave == 1
        ? StoryBeat.afterWave1
        : snap?.wave == 2
            ? StoryBeat.afterWave2
            : StoryBeat.bossEntrance;
    final waveScene =
        getStoryScene(widget.stageIndex, widget.player, waveBeat);

    return Scaffold(
      backgroundColor: AppColors.inkDeep,
      body: Stack(
        fit: StackFit.expand,
        children: [
          GameWidget(game: _game),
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
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            _TouchDpad(inputHub: _inputHub),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _SkillBar(
                                fighter: fighter,
                                hero: snap?.hero,
                                onTapSkill: (btn) => _inputHub.tapButton(btn),
                              ),
                            ),
                            const SizedBox(width: 10),
                            _TouchAttacks(inputHub: _inputHub),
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
          if (_dialogueOpen && snap?.phase == BrawlPhase.dialogue)
            StoryView(
              scene: waveScene,
              lineIndex: _dialogueLine,
              overlay: true,
              onNext: () => _advanceDialogue(waveScene),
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
    final heroHpRatio = (snap.hero.hp / snap.hero.maxHp).clamp(0.0, 1.0);
    final enemyHpRatio = activeBoss != null
        ? (activeBoss!.hp / activeBoss!.maxHp).clamp(0.0, 1.0)
        : (snap.enemies.isEmpty ? 0.0 : (alive / snap.enemies.length))
            .clamp(0.0, 1.0);
    final enemyMeterRatio = (snap.wave == 4
            ? bossCharge / 100.0
            : snap.wave / 4.0)
        .clamp(0.0, 1.0);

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
                const SizedBox(height: 5),
                ComboGuide(state: snap),
              ],
            ),
          ),
          SizedBox(
            width: 118,
            child: Column(
              children: [
                Text(
                  'GELOMBANG ${snap.wave} / 4',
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
                      (snap.wave == 4 ? boss.element : 'Preman & bocil')
                          .toUpperCase(),
                      style: const TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.gold,
                        shadows: [Shadow(color: Colors.black, blurRadius: 3)],
                      ),
                    ),
                    Text(
                      (snap.wave == 4 ? boss.name : 'GEROMBOLAN').toUpperCase(),
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w900,
                        color: AppColors.paper,
                        shadows: [Shadow(color: Colors.black, blurRadius: 3)],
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
                  snap.wave == 4
                      ? bossStatus
                      : 'Bocil usil kabur setelah tertangkap',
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

class _TouchAttacks extends StatelessWidget {
  final InputHub inputHub;

  const _TouchAttacks({required this.inputHub});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _HoldControlButton(
          width: 78,
          height: 44,
          borderRadius: BorderRadius.circular(22),
          onHoldChanged: (down) => inputHub.setButton(TouchButton.guard, down),
          child: const Text(
            'Tahan',
            style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800),
          ),
        ),
        const SizedBox(height: 5),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _HoldControlButton(
              width: 62,
              height: 48,
              borderRadius: BorderRadius.circular(24),
              borderColor: const Color(0xFFF4B373),
              onHoldChanged: (down) =>
                  inputHub.setButton(TouchButton.punch, down),
              child: const Text(
                'Pukul',
                style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800),
              ),
            ),
            const SizedBox(width: 6),
            _HoldControlButton(
              width: 68,
              height: 48,
              borderRadius: BorderRadius.circular(24),
              borderColor: const Color(0xFFF18A72),
              onHoldChanged: (down) =>
                  inputHub.setButton(TouchButton.kick, down),
              child: const Text(
                'Tendang',
                style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _HoldControlButton extends StatefulWidget {
  final double width;
  final double height;
  final BorderRadius borderRadius;
  final Color borderColor;
  final ValueChanged<bool> onHoldChanged;
  final Widget child;

  const _HoldControlButton({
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

class _SkillBar extends StatelessWidget {
  final FighterDefinition fighter;
  final BrawlHero? hero;
  final ValueChanged<TouchButton> onTapSkill;

  const _SkillBar({
    required this.fighter,
    required this.hero,
    required this.onTapSkill,
  });

  static const Map<AbilityId, TouchButton> _buttonForAbility = {
    AbilityId.special1: TouchButton.special1,
    AbilityId.special2: TouchButton.special2,
    AbilityId.special3: TouchButton.special3,
    AbilityId.ultimate: TouchButton.ultimate,
  };

  @override
  Widget build(BuildContext context) {
    final meter = hero?.meter ?? 0;
    final accent = Color(fighter.accentRgb);

    return Row(
      children: [
        for (int index = 0; index < abilityIds.length; index++) ...[
          if (index > 0) const SizedBox(width: 5),
          Expanded(
            child: Builder(builder: (context) {
              final move = abilityIds[index];
              final ultimate = move == AbilityId.ultimate;
              final spec = fighter.ability(move);
              final remaining = ultimate ? 0.0 : (hero?.cooldowns[index] ?? 0.0);
              final ready =
                  hero != null && (ultimate ? meter >= 100 : remaining == 0);
              final charge = ultimate
                  ? (meter / 100.0).clamp(0.0, 1.0)
                  : (1.0 - remaining / spec.cooldown).clamp(0.0, 1.0);
              final status = ready
                  ? 'Siap'
                  : ultimate
                      ? '${meter.floor()}%'
                      : remaining > 0
                          ? '${remaining.ceil()} dtk'
                          : 'Memuat';
              final tone = ultimate ? const Color(0xFFFFD46D) : accent;

              return Listener(
                behavior: HitTestBehavior.opaque,
                onPointerDown: (_) {
                  if (ready) onTapSkill(_buttonForAbility[move]!);
                },
                child: Container(
                  height: 60,
                  decoration: BoxDecoration(
                    color: ready
                        ? const Color(0xEB1B232E)
                        : const Color(0xCC131820),
                    border: Border.all(
                      color: ready ? tone : Colors.white.withValues(alpha: 0.2),
                      width: ready ? 1.5 : 1,
                    ),
                  ),
                  child: Stack(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(7, 4, 7, 6),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              ultimate ? 'ULTIMATE' : 'SKILL ${index + 1}',
                              maxLines: 1,
                              style: TextStyle(
                                fontSize: 8.5,
                                height: 1.05,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.8,
                                color: ready ? tone : AppColors.muted,
                              ),
                            ),
                            Text(
                              spec.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 10.5,
                                height: 1.05,
                                fontWeight: FontWeight.w800,
                                color: AppColors.paperWarm,
                              ),
                            ),
                            Text(
                              status,
                              maxLines: 1,
                              style: TextStyle(
                                fontSize: 9.5,
                                height: 1.05,
                                fontWeight: FontWeight.w800,
                                color: ready ? tone : const Color(0xFFE0E3E7),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        height: 4,
                        child: Stack(
                          children: [
                            Container(
                                color: Colors.white.withValues(alpha: 0.17)),
                            FractionallySizedBox(
                              widthFactor: charge,
                              heightFactor: 1,
                              child: ColoredBox(color: tone),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ],
      ],
    );
  }
}
