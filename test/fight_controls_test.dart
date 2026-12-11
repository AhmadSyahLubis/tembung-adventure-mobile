import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tembung_adventure_mobile/game/engine/brawl.dart';
import 'package:tembung_adventure_mobile/game/engine/data.dart';
import 'package:tembung_adventure_mobile/game/engine/input_hub.dart';
import 'package:tembung_adventure_mobile/game/engine/types.dart';
import 'package:tembung_adventure_mobile/ui/screens/fight_screen.dart';

void main() {
  const skillKeys = [
    Key('skill_button_special1'),
    Key('skill_button_special2'),
    Key('skill_button_special3'),
    Key('skill_button_ultimate'),
  ];

  const allButtonKeys = [
    Key('btn_punch'),
    Key('btn_kick'),
    Key('btn_guard'),
    ...skillKeys,
  ];

  Widget buildHarness({
    required InputHub inputHub,
    required BrawlHero hero,
    required ValueChanged<TouchButton> onTapSkill,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: SafeArea(
          child: Stack(
            fit: StackFit.expand,
            children: [
              Positioned(
                left: 10,
                right: 10,
                bottom: 6,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const SizedBox(width: 140, height: 140),
                    FightRightActionPad(
                      inputHub: inputHub,
                      fighter: fighters[FighterId.raka]!,
                      hero: hero,
                      onTapSkill: onTapSkill,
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

  for (final size in [
    const Size(844, 390),
    const Size(640, 360),
    const Size(568, 320),
  ]) {
    testWidgets(
      'places all skill buttons on right-hand arc without overlap at ${size.width.toInt()}x${size.height.toInt()}',
      (WidgetTester tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final hero = createBrawl(FighterId.raka, 0).hero
          ..cooldowns = [0, 3.2, 0]
          ..meter = 65;

        await tester.pumpWidget(
          buildHarness(
            inputHub: InputHub(),
            hero: hero,
            onTapSkill: (_) {},
          ),
        );
        await tester.pump();

        expect(tester.takeException(), isNull);

        for (final key in skillKeys) {
          final finder = find.byKey(key);
          expect(finder, findsOneWidget);
          final rect = tester.getRect(finder);
          expect(
            rect.center.dx,
            greaterThan(size.width * 0.5),
            reason: '$key should sit on the right half for right-thumb reach',
          );
          if (size.width >= 640) {
            expect(rect.width, greaterThanOrEqualTo(44));
            expect(rect.height, greaterThanOrEqualTo(44));
          }
        }

        final buttonRects = {
          for (final key in allButtonKeys)
            key: tester.getRect(find.byKey(key)),
        };

        bool isSkillKey(Key key) => skillKeys.contains(key);

        for (int i = 0; i < allButtonKeys.length; i++) {
          for (int j = i + 1; j < allButtonKeys.length; j++) {
            final keyA = allButtonKeys[i];
            final keyB = allButtonKeys[j];
            final rectA = buttonRects[keyA]!;
            final rectB = buttonRects[keyB]!;
            if (isSkillKey(keyA) && isSkillKey(keyB)) {
              final distance = (rectA.center - rectB.center).distance;
              final minDistance = (rectA.width + rectB.width) / 2;
              expect(
                distance,
                greaterThan(minDistance),
                reason: '$keyA circle should not overlap $keyB circle',
              );
            } else {
              expect(
                rectA.overlaps(rectB),
                isFalse,
                reason: '$keyA should not overlap $keyB',
              );
            }
          }
        }
      },
    );
  }

  testWidgets('skill arc buttons honor readiness, cooldown, and meter gating',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(844, 390);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final tapped = <TouchButton>[];
    final inputHub = InputHub();
    final hero = createBrawl(FighterId.raka, 0).hero
      ..cooldowns = [0, 2.5, 0]
      ..meter = 60;

    await tester.pumpWidget(
      buildHarness(
        inputHub: inputHub,
        hero: hero,
        onTapSkill: tapped.add,
      ),
    );
    await tester.pump();

    // Ready skill1 triggers onTapSkill.
    await tester.tap(find.byKey(const Key('skill_button_special1')));
    await tester.pump();
    expect(tapped, [TouchButton.special1]);

    // Cooldown skill2 and uncharged ultimate do not trigger onTapSkill.
    await tester.tap(find.byKey(const Key('skill_button_special2')));
    await tester.tap(find.byKey(const Key('skill_button_ultimate')));
    await tester.pump();
    expect(tapped, [TouchButton.special1]);

    // When meter reaches 100, ultimate becomes tappable.
    final fullHero = createBrawl(FighterId.raka, 0).hero..meter = 100;
    await tester.pumpWidget(
      buildHarness(
        inputHub: inputHub,
        hero: fullHero,
        onTapSkill: tapped.add,
      ),
    );
    await tester.pump();

    await tester.tap(find.byKey(const Key('skill_button_ultimate')));
    await tester.pump();
    expect(tapped, [TouchButton.special1, TouchButton.ultimate]);
  });
}
