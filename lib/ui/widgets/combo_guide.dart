import 'package:flutter/material.dart';
import '../../game/engine/brawl.dart';
import '../../game/engine/melee_combo.dart';
import '../../game/engine/types.dart';
import '../theme.dart';

class ComboGuide extends StatelessWidget {
  final BrawlState state;

  const ComboGuide({super.key, required this.state});

  static const Map<MeleeMove, String> _touchLabels = {
    MeleeMove.punch: 'P',
    MeleeMove.kick: 'T',
  };

  @override
  Widget build(BuildContext context) {
    final preview = heroComboPreview(state);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xEB141A22),
        border: Border.all(color: const Color(0x5EAB9F89)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Text(
                'KOMBO',
                style: TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w900,
                  color: AppColors.paperWarm,
                ),
              ),
              SizedBox(width: 6),
              Text(
                'P=Pukul · T=Tendang',
                style: TextStyle(
                  fontSize: 8.5,
                  color: Color(0xFFDBCEC0),
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          for (final id in comboOrder)
            Builder(builder: (context) {
              final combo = meleeCombos[id]!;
              final active = id == preview.completed;
              final filled = active
                  ? combo.moves.length
                  : comboPrefixLength(preview.moves, combo.moves);
              return Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (int i = 0; i < combo.moves.length; i++)
                      Container(
                        width: 15,
                        height: 14,
                        margin: const EdgeInsets.only(right: 2),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: i < filled
                              ? const Color(0xFFFFC175)
                              : const Color(0xFF262E3A),
                          border: Border.all(
                            color: i < filled
                                ? const Color(0xFFFFC175)
                                : const Color(0xFF7C8390),
                          ),
                        ),
                        child: Text(
                          _touchLabels[combo.moves[i]]!,
                          style: TextStyle(
                            fontSize: 8.5,
                            fontWeight: FontWeight.w800,
                            color: i < filled
                                ? const Color(0xFF191008)
                                : AppColors.paperWarm,
                          ),
                        ),
                      ),
                    const SizedBox(width: 4),
                    Text(
                      combo.name,
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: active ? FontWeight.w900 : FontWeight.w600,
                        color: active
                            ? const Color(0xFFFFC175)
                            : AppColors.paperWarm,
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}
