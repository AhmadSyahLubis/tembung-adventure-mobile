import 'package:flutter/material.dart';
import '../../game/engine/data.dart';
import '../../game/engine/types.dart';
import '../theme.dart';
import '../widgets/arcade_shapes.dart';
import '../widgets/buttons.dart';

class SelectScreen extends StatelessWidget {
  final Map<FighterId, int> progress;
  final bool musicPlaying;
  final VoidCallback onToggleMusic;
  final VoidCallback onBack;
  final ValueChanged<FighterId> onSelectFighter;

  const SelectScreen({
    super.key,
    required this.progress,
    required this.musicPlaying,
    required this.onToggleMusic,
    required this.onBack,
    required this.onSelectFighter,
  });

  static const Map<FighterId, Color> _cardBg = {
    FighterId.raka: Color(0xFF272A2F),
    FighterId.sari: Color(0xFF213B43),
    FighterId.bima: Color(0xFF373729),
    FighterId.nala: Color(0xFF3B372C),
    FighterId.fatih: Color(0xFF25322C),
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.panel,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ScreenHeaderBar(
              backLabel: 'Kembali',
              title: 'PILIH PAHLAWAN',
              onBack: onBack,
              trailing: IconButton(
                onPressed: onToggleMusic,
                icon: Icon(
                  musicPlaying
                      ? Icons.music_note_rounded
                      : Icons.music_off_rounded,
                  size: 20,
                  color: AppColors.paper,
                ),
                tooltip: musicPlaying ? 'Matikan suara' : 'Putar lagu',
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('MODE CERITA', style: AppText.eyebrow),
                              const SizedBox(height: 2),
                              RichText(
                                text: TextSpan(
                                  style: AppText.display(28),
                                  children: const [
                                    TextSpan(text: 'Pilih siapa yang '),
                                    TextSpan(
                                      text: 'maju duluan.',
                                      style: TextStyle(color: AppColors.gold),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        const Flexible(
                          child: Text(
                            'Pilih jagoan untuk petualangan dua musim. Tiap jagoan punya tiga skill, satu ultimate, dan elemen sendiri.',
                            textAlign: TextAlign.right,
                            style: TextStyle(
                              fontSize: 11.5,
                              color: AppColors.muted,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: Row(
                        children: [
                          for (int i = 0; i < fighterOrder.length; i++) ...[
                            if (i > 0) const SizedBox(width: 8),
                            Expanded(
                              child: _FighterCard(
                                index: i,
                                fighter: fighters[fighterOrder[i]]!,
                                cleared: progress[fighterOrder[i]] ?? 0,
                                background: _cardBg[fighterOrder[i]]!,
                                onTap: () => onSelectFighter(fighterOrder[i]),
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

class _FighterCard extends StatelessWidget {
  final int index;
  final FighterDefinition fighter;
  final int cleared;
  final Color background;
  final VoidCallback onTap;

  const _FighterCard({
    required this.index,
    required this.fighter,
    required this.cleared,
    required this.background,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final accent = Color(fighter.accentRgb);
    return Material(
      color: background,
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
          ),
          clipBehavior: Clip.hardEdge,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Positioned.fill(
                top: 12,
                bottom: -16,
                child: Image.asset(
                  fighter.portrait,
                  fit: BoxFit.contain,
                  alignment: Alignment.bottomCenter,
                ),
              ),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: const [0.35, 0.92],
                      colors: [
                        Colors.transparent,
                        const Color(0xFA14171E),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 10,
                left: 10,
                right: 10,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        '0${index + 1} / ${fighter.element.toUpperCase()}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.0,
                          color: accent,
                        ),
                      ),
                    ),
                    const ArcadeArrow(
                      direction: ArcadeArrowDirection.upRight,
                      size: 12,
                      color: AppColors.paper,
                      strokeWidth: 1.9,
                    ),
                  ],
                ),
              ),
              Positioned(
                left: 10,
                right: 10,
                bottom: 10,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      fighter.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.display(22),
                    ),
                    Text(
                      fighter.epithet,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 10,
                        color: Color(0xFFDFD7CA),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Stage $cleared/${stages.length}',
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                        color: accent,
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
