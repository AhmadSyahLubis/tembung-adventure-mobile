import 'package:flutter/material.dart';
import '../../game/engine/data.dart';
import '../../game/engine/types.dart';
import '../theme.dart';
import '../widgets/buttons.dart';

class ResultScreen extends StatelessWidget {
  final FighterId player;
  final int stageIndex;
  final bool won;
  final VoidCallback onNext;
  final VoidCallback onRetry;
  final VoidCallback onHome;

  const ResultScreen({
    super.key,
    required this.player,
    required this.stageIndex,
    required this.won,
    required this.onNext,
    required this.onRetry,
    required this.onHome,
  });

  @override
  Widget build(BuildContext context) {
    final stage = stages[stageIndex];
    final fighter = fighters[player]!;
    final boss = bosses[stageIndex];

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
                colors: [
                  const Color(0xF511151B),
                  const Color(0xA811151B),
                ],
              ),
            ),
          ),
          Positioned(
            right: 24,
            bottom: -16,
            top: 24,
            child: IgnorePointer(
              child: Image.asset(
                won ? fighter.portrait : boss.image,
                width: 280,
                fit: BoxFit.contain,
                alignment: Alignment.bottomCenter,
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
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'STAGE 0${stageIndex + 1} / ${stage.name.toUpperCase()}',
                        style: AppText.eyebrow,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        won ? 'AMAN, LANJUT!' : 'COBA LAGI.',
                        style: AppText.display(54),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        won
                            ? '${boss.name} sudah kalah. ${stageIndex == stages.length - 1 ? 'Kualanamu tenang lagi.' : '${fighter.name} bisa lanjut ke tempat berikutnya.'}'
                            : 'Anak buah ${boss.name} masih ramai. Coba lagi, lalu hadapi jurus ${boss.move}.',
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
                            label: won
                                ? (stageIndex == 4
                                    ? 'Lihat Ending'
                                    : 'Tempat Berikutnya')
                                : 'Peta Cerita',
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
        ],
      ),
    );
  }
}
