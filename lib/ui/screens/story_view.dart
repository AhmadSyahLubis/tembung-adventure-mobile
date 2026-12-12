import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../game/engine/story.dart';
import '../theme.dart';
import '../widgets/arcade_shapes.dart';
import '../widgets/buttons.dart';

class StoryView extends StatelessWidget {
  final StoryScene scene;
  final int lineIndex;
  final VoidCallback onNext;
  final VoidCallback onSkip;
  final bool overlay;

  const StoryView({
    super.key,
    required this.scene,
    required this.lineIndex,
    required this.onNext,
    required this.onSkip,
    this.overlay = false,
  });

  @override
  Widget build(BuildContext context) {
    final safeIdx = math.min(lineIndex, scene.lines.length - 1);
    final line = scene.lines[safeIdx];
    final hero = scene.lines.cast<StoryLine?>().firstWhere(
      (item) => item?.role == StoryRole.hero,
      orElse: () => null,
    );
    final other = scene.lines.cast<StoryLine?>().firstWhere(
      (item) => item?.role == StoryRole.boss,
      orElse: () => scene.lines.cast<StoryLine?>().firstWhere(
        (item) => item?.role == StoryRole.other && item?.portrait != null,
        orElse: () => null,
      ),
    );
    final isBossDialogue = other?.role == StoryRole.boss;

    return Material(
      color: const Color(0xFF16191E),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(scene.stageImage, fit: BoxFit.cover),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: const [0.0, 0.45, 1.0],
                colors: [
                  const Color(0xEB11151B),
                  const Color(0x4511151B),
                  const Color(0xF011151B),
                ],
              ),
            ),
          ),
          if (hero?.portrait != null)
            Positioned(
              left: isBossDialogue ? 16 : null,
              right: isBossDialogue ? null : 16,
              bottom: 42,
              top: 56,
              child: IgnorePointer(
                child: _StoryFigure(
                  asset: hero!.portrait!,
                  active: line.role == StoryRole.hero,
                  flipX: false,
                  fallen: false,
                ),
              ),
            ),
          if (other?.portrait != null)
            Positioned(
              left: isBossDialogue ? null : 16,
              right: isBossDialogue ? 16 : null,
              bottom: other!.defeated ? 96 : 42,
              top: other.defeated ? null : 56,
              child: IgnorePointer(
                child: _StoryFigure(
                  asset: other.portrait!,
                  active: line.speaker == other.speaker,
                  flipX: isBossDialogue,
                  fallen: other.defeated,
                ),
              ),
            ),
          SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: overlay ? 14 : 20,
                vertical: overlay ? 8 : 12,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          scene.kicker,
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.8,
                            color: Color(0xFFFFF7E8),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      TextButton(
                        onPressed: onSkip,
                        style: TextButton.styleFrom(
                          backgroundColor: const Color(0xCC14181E),
                          foregroundColor: const Color(0xFFFFF7E8),
                          minimumSize: const Size(44, 38),
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Lewati adegan',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            SizedBox(width: 6),
                            ArcadeArrow(
                              direction: ArcadeArrowDirection.upRight,
                              size: 11,
                              color: Color(0xFFFFF7E8),
                              strokeWidth: 1.8,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  Align(
                    alignment: isBossDialogue
                        ? Alignment.topCenter
                        : Alignment.topLeft,
                    child: Column(
                      crossAxisAlignment: isBossDialogue
                          ? CrossAxisAlignment.center
                          : CrossAxisAlignment.start,
                      children: [
                        if (scene.subtitle != null)
                          Text(
                            scene.subtitle!.toUpperCase(),
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 2.0,
                              color: AppColors.goldBright,
                            ),
                          ),
                        Text(
                          scene.title,
                          style: AppText.display(
                            overlay ? 30 : 38,
                            color: const Color(0xFFFFF7E8),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: Container(
                        constraints: const BoxConstraints(maxWidth: 740),
                        padding: EdgeInsets.fromLTRB(
                          18,
                          overlay ? 12 : 16,
                          18,
                          overlay ? 10 : 14,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xF2111820),
                          border: Border.all(
                            color: const Color(0xFFE0BA79),
                            width: 2,
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x99000000),
                              offset: Offset(6, 6),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  line.speaker.toUpperCase(),
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 1.5,
                                    color: AppColors.goldBright,
                                  ),
                                ),
                                Text(
                                  '${safeIdx + 1} / ${scene.lines.length}',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w900,
                                    color: AppColors.goldBright,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Flexible(
                              child: SingleChildScrollView(
                                key: ValueKey((
                                  scene.stageImage,
                                  scene.kicker,
                                  safeIdx,
                                )),
                                primary: false,
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    minHeight: 42,
                                  ),
                                  child: Text(
                                    line.text,
                                    style: TextStyle(
                                      fontSize: overlay ? 13.5 : 15,
                                      height: 1.4,
                                      color: const Color(0xFFFFF7E8),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    for (int i = 0; i < scene.lines.length; i++)
                                      Container(
                                        width: 18,
                                        height: 5,
                                        margin: const EdgeInsets.only(right: 6),
                                        color: i == safeIdx
                                            ? AppColors.goldBright
                                            : const Color(0xFF647078),
                                      ),
                                  ],
                                ),
                                ArcadePrimaryButton(
                                  label: safeIdx == scene.lines.length - 1
                                      ? 'Lanjutkan'
                                      : 'Dialog berikutnya',
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 8,
                                  ),
                                  onPressed: onNext,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StoryFigure extends StatelessWidget {
  final String asset;
  final bool active;
  final bool flipX;
  final bool fallen;

  const _StoryFigure({
    required this.asset,
    required this.active,
    required this.flipX,
    required this.fallen,
  });

  @override
  Widget build(BuildContext context) {
    final child = Opacity(
      opacity: active ? 1.0 : 0.55,
      child: ColorFiltered(
        colorFilter: active
            ? const ColorFilter.mode(Colors.transparent, BlendMode.multiply)
            : const ColorFilter.matrix([
                0.25,
                0.25,
                0.25,
                0,
                0,
                0.25,
                0.25,
                0.25,
                0,
                0,
                0.25,
                0.25,
                0.25,
                0,
                0,
                0,
                0,
                0,
                1,
                0,
              ]),
        child: Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..scaleByDouble(flipX ? -1.0 : 1.0, 1.0, 1.0, 1.0)
            ..translateByDouble(0.0, active && !fallen ? -6.0 : 0.0, 0.0, 1.0),
          child: Image.asset(
            asset,
            width: fallen ? 240 : 220,
            fit: BoxFit.contain,
            alignment: Alignment.bottomCenter,
          ),
        ),
      ),
    );
    return child;
  }
}
