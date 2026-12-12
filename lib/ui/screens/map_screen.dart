import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../game/engine/data.dart';
import '../../game/engine/difficulty.dart';
import '../../game/engine/types.dart';
import '../theme.dart';
import '../widgets/buttons.dart';

enum _MapSeason { first, second }

class MapScreen extends StatefulWidget {
  final FighterId player;
  final Map<FighterId, int> progress;
  final Difficulty difficulty;
  final bool musicPlaying;
  final VoidCallback onToggleMusic;
  final VoidCallback onBack;
  final ValueChanged<Difficulty> onSelectDifficulty;
  final ValueChanged<int> onSelectStage;

  const MapScreen({
    super.key,
    required this.player,
    required this.progress,
    required this.difficulty,
    required this.musicPlaying,
    required this.onToggleMusic,
    required this.onBack,
    required this.onSelectDifficulty,
    required this.onSelectStage,
  });

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  late _MapSeason _season;

  int get _cleared => widget.progress[widget.player] ?? 0;

  @override
  void initState() {
    super.initState();
    _season = _cleared >= firstSeasonStageCount
        ? _MapSeason.second
        : _MapSeason.first;
  }

  @override
  Widget build(BuildContext context) {
    final fighter = fighters[widget.player]!;
    final maxCleared = widget.progress.values.fold<int>(0, math.max);
    final difficultyOptions = availableDifficulties(maxCleared);
    final isFirstSeason = _season == _MapSeason.first;
    final start = isFirstSeason ? 0 : firstSeasonStageCount;
    final end = isFirstSeason ? firstSeasonStageCount : stages.length;

    return Scaffold(
      backgroundColor: AppColors.panel,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ScreenHeaderBar(
              backLabel: 'Petarung',
              title: 'PETA CERITA',
              onBack: widget.onBack,
              trailing: IconButton(
                onPressed: widget.onToggleMusic,
                icon: Icon(
                  widget.musicPlaying
                      ? Icons.music_note_rounded
                      : Icons.music_off_rounded,
                  size: 20,
                  color: AppColors.paper,
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${fighter.name.toUpperCase()} / ${fighter.element.toUpperCase()}',
                                style: AppText.eyebrow,
                              ),
                              const SizedBox(height: 2),
                              SegmentedButton<_MapSeason>(
                                segments: const [
                                  ButtonSegment(
                                    value: _MapSeason.first,
                                    label: Text('Musim 1'),
                                  ),
                                  ButtonSegment(
                                    value: _MapSeason.second,
                                    label: Text('Musim 2'),
                                  ),
                                ],
                                selected: {_season},
                                showSelectedIcon: false,
                                onSelectionChanged: (season) {
                                  setState(() => _season = season.single);
                                },
                                style: ButtonStyle(
                                  backgroundColor: WidgetStateProperty.resolveWith(
                                    (states) => states.contains(WidgetState.selected)
                                        ? AppColors.gold
                                        : AppColors.cardAlt,
                                  ),
                                  foregroundColor: WidgetStateProperty.resolveWith(
                                    (states) => states.contains(WidgetState.selected)
                                        ? AppColors.ink
                                        : AppColors.paper,
                                  ),
                                  side: const WidgetStatePropertyAll(
                                    BorderSide(color: AppColors.line),
                                  ),
                                  shape: const WidgetStatePropertyAll(
                                    RoundedRectangleBorder(),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Flexible(
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              if (constraints.maxWidth < 320) {
                                return DropdownButton<Difficulty>(
                                  value: widget.difficulty,
                                  isExpanded: true,
                                  dropdownColor: AppColors.cardAlt,
                                  style: const TextStyle(
                                    color: AppColors.paper,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w900,
                                  ),
                                  items: [
                                    for (final level in difficultyOptions)
                                      DropdownMenuItem(
                                        value: level,
                                        child: Text(
                                          difficulties[level]!.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                  ],
                                  onChanged: (level) {
                                    if (level != null) widget.onSelectDifficulty(level);
                                  },
                                );
                              }
                              return Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                alignment: WrapAlignment.end,
                                children: [
                                  for (final level in difficultyOptions)
                                    _DifficultyChip(
                                      config: difficulties[level]!,
                                      selected: widget.difficulty == level,
                                      onTap: () => widget.onSelectDifficulty(level),
                                    ),
                                ],
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Expanded(
                      child: Row(
                        children: [
                          for (int i = start; i < end; i++) ...[
                            if (i > start) const SizedBox(width: 8),
                            Expanded(
                              child: _StageCard(
                                index: i,
                                stage: stages[i],
                                boss: bosses[i],
                                unlocked: i <= _cleared,
                                completed: i < _cleared,
                                onTap: () => widget.onSelectStage(i),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DifficultyChip extends StatelessWidget {
  final DifficultyConfig config;
  final bool selected;
  final VoidCallback onTap;

  const _DifficultyChip({
    required this.config,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.gold : AppColors.cardAlt,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            border: Border.all(
              color: selected ? AppColors.gold : AppColors.line,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                config.name,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  color: selected ? AppColors.ink : AppColors.paper,
                ),
              ),
              Text(
                config.label,
                style: TextStyle(
                  fontSize: 9.5,
                  color: selected ? const Color(0xFF2B241A) : AppColors.muted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StageCard extends StatelessWidget {
  final int index;
  final StageDefinition stage;
  final BossDefinition boss;
  final bool unlocked;
  final bool completed;
  final VoidCallback onTap;

  const _StageCard({
    required this.index,
    required this.stage,
    required this.boss,
    required this.unlocked,
    required this.completed,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final status = unlocked
        ? (completed ? 'SELESAI · MAIN LAGI' : 'TERBUKA · MULAI')
        : 'TERKUNCI';

    return Material(
      color: AppColors.card,
      child: InkWell(
        onTap: unlocked ? onTap : null,
        child: Container(
          decoration: BoxDecoration(
            border: Border.all(
              color: unlocked
                  ? Colors.white.withValues(alpha: 0.25)
                  : Colors.white.withValues(alpha: 0.1),
            ),
          ),
          clipBehavior: Clip.hardEdge,
          child: Stack(
            fit: StackFit.expand,
            children: [
              ColorFiltered(
                colorFilter: unlocked
                    ? const ColorFilter.mode(
                        Colors.transparent, BlendMode.multiply)
                    : const ColorFilter.matrix([
                        0.2, 0.2, 0.2, 0, 0,
                        0.2, 0.2, 0.2, 0, 0,
                        0.2, 0.2, 0.2, 0, 0,
                        0, 0, 0, 1, 0,
                      ]),
                child: Image.asset(stage.image, fit: BoxFit.cover),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: const [0.0, 0.38, 0.86],
                    colors: [
                      const Color(0x88111111),
                      Colors.transparent,
                      const Color(0xEE111111),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      stageNumber(index),
                      style: AppText.display(26, color: Colors.white),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      status,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 8.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.7,
                        color: unlocked ? AppColors.gold : AppColors.muted,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      stage.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.display(18),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${boss.name} · ${stage.place}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 9.5,
                        color: Color(0xFFEEE8DC),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
