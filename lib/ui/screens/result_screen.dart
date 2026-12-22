import 'package:flutter/material.dart';

import '../../game/engine/animation_helpers.dart';
import '../../game/engine/data.dart';
import '../../game/engine/encounters.dart';
import '../../game/engine/types.dart';
import '../theme.dart';
import '../widgets/buttons.dart';

class ResultScreen extends StatelessWidget {
  final FighterId player;
  final int stageIndex;
  final bool won;
  final bool lostToMiniBoss;
  final VoidCallback onNext;
  final VoidCallback onRetry;
  final VoidCallback onHome;

  const ResultScreen({
    super.key,
    required this.player,
    required this.stageIndex,
    required this.won,
    this.lostToMiniBoss = false,
    required this.onNext,
    required this.onRetry,
    required this.onHome,
  });

  @override
  Widget build(BuildContext context) {
    final stage = stages[stageIndex];
    final fighter = fighters[player]!;
    final boss = bosses[stageIndex];
    final mini = miniBosses[stageIndex];
    final isSecondSeason = stageIndex >= firstSeasonStageCount;
    final portrait = won
        ? fighter.portrait
        : lostToMiniBoss
            ? miniBossArt(stage.enemyCrew, 'portrait.png')
            : boss.image;
    final compactPortrait = !won && (isSecondSeason || lostToMiniBoss);
    final seasonComplete = stageIndex == firstSeasonStageCount - 1;
    final storyComplete = stageIndex == stages.length - 1;
    final (title, message, nextLabel) = switch ((
      won,
      seasonComplete,
      storyComplete,
    )) {
      (false, _, _) => (
        'COBA LAGI.',
        lostToMiniBoss
            ? '${mini.name} masih menjaga jalan. Waspadai ${mini.skill.name} saat mencoba lagi.'
            : 'Anak buah ${boss.name} masih ramai. Coba lagi, lalu hadapi jurus ${boss.move}.',
        'Peta Cerita',
      ),
      (true, true, _) => (
        'MUSIM 1 SELESAI',
        '${boss.name} sudah kalah. Surat kiriman mengarah ke Kopdes Merah Putih.',
        'Lanjut Musim 2',
      ),
      (true, _, true) => (
        'GUDANG AMAN',
        '${boss.name} sudah kalah. Warga mengambil kembali muatan mereka.',
        'Lihat Ending',
      ),
      _ => (
        'AMAN, LANJUT!',
        '${boss.name} sudah kalah. ${fighter.name} bisa lanjut ke tempat berikutnya.',
        'Tempat Berikutnya',
      ),
    };

    return Scaffold(
      backgroundColor: AppColors.ink,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(stage.image, fit: BoxFit.cover),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [const Color(0xF511151B), const Color(0xA811151B)],
              ),
            ),
          ),
          Positioned(
            right: 24,
            bottom: -16,
            top: compactPortrait ? 60 : 24,
            child: IgnorePointer(
              child: Image.asset(
                portrait,
                width: compactPortrait ? 238 : 280,
                fit: BoxFit.contain,
                alignment: Alignment.bottomCenter,
                filterQuality:
                    compactPortrait ? FilterQuality.medium : FilterQuality.low,
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 18),
              child: Align(
                alignment: Alignment.centerLeft,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'STAGE ${stageNumber(stageIndex)} / ${stage.name.toUpperCase()}',
                          style: AppText.eyebrow,
                        ),
                        const SizedBox(height: 6),
                        Text(title, style: AppText.display(54)),
                        const SizedBox(height: 10),
                        Text(
                          message,
                          style: const TextStyle(
                            fontSize: 14,
                            height: 1.5,
                            color: AppColors.paper,
                          ),
                        ),
                        const SizedBox(height: 18),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            ArcadePrimaryButton(
                              label: nextLabel,
                              onPressed: onNext,
                            ),
                            ArcadeSecondaryButton(
                              label: 'Ulangi Stage',
                              onPressed: onRetry,
                            ),
                            TextButton(
                              onPressed: onHome,
                              style: TextButton.styleFrom(
                                foregroundColor: AppColors.paper,
                              ),
                              child: const Text('Menu utama'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
