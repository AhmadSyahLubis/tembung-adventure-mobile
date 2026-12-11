import 'package:flutter/material.dart';
import '../../game/engine/data.dart';
import '../../game/engine/melee_combo.dart';
import '../../game/engine/types.dart';
import '../theme.dart';
import '../widgets/buttons.dart';

class SettingsScreen extends StatelessWidget {
  final bool muted;
  final bool hapticsEnabled;
  final Map<FighterId, int> progress;
  final VoidCallback onBack;
  final VoidCallback onToggleSound;
  final VoidCallback onToggleHaptics;
  final Future<void> Function() onResetProgress;

  const SettingsScreen({
    super.key,
    required this.muted,
    required this.hapticsEnabled,
    required this.progress,
    required this.onBack,
    required this.onToggleSound,
    required this.onToggleHaptics,
    required this.onResetProgress,
  });

  Future<void> _confirmReset(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.panel,
        title: const Text('Reset Progres Lokal?'),
        content: const Text(
          'Semua progres stage untuk ke-5 jagoan di perangkat ini akan kembali ke Stage 1.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.red),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await onResetProgress();
    }
  }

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
              title: 'PENGATURAN',
              onBack: onBack,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 14, 24, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('KONTROL & AUDIO OFFLINE',
                        style: AppText.eyebrow),
                    const SizedBox(height: 2),
                    RichText(
                      text: TextSpan(
                        style: AppText.display(34),
                        children: const [
                          TextSpan(text: 'Siap '),
                          TextSpan(
                            text: 'bertarung.',
                            style: TextStyle(color: AppColors.gold),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.only(top: 14),
                            decoration: const BoxDecoration(
                              border:
                                  Border(top: BorderSide(color: AppColors.line)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Suara & Getar',
                                    style: AppText.display(20)),
                                const SizedBox(height: 10),
                                _SettingRowButton(
                                  label: 'Musik dan SFX',
                                  value: muted ? 'MATI' : 'NYALA',
                                  onTap: onToggleSound,
                                ),
                                const SizedBox(height: 8),
                                _SettingRowButton(
                                  label: 'Getar Sentuh (Haptic)',
                                  value: hapticsEnabled ? 'NYALA' : 'MATI',
                                  onTap: onToggleHaptics,
                                ),
                                const SizedBox(height: 8),
                                const Text(
                                  'Semua musik stage dan efek elemen tersimpan offline di perangkat.',
                                  style: TextStyle(
                                      fontSize: 12, color: AppColors.muted),
                                ),
                                const SizedBox(height: 14),
                                Text('Penyimpanan Lokal',
                                    style: AppText.display(20)),
                                const SizedBox(height: 6),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 6,
                                  children: [
                                    for (final id in fighterOrder)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8, vertical: 4),
                                        color: AppColors.cardAlt,
                                        child: Text(
                                          '${fighters[id]!.name}: ${progress[id] ?? 0}/${stages.length}',
                                          style: const TextStyle(
                                            fontSize: 11,
                                            color: AppColors.paper,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                OutlinedButton(
                                  onPressed: () => _confirmReset(context),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: const Color(0xFFFF9B8C),
                                    side: const BorderSide(
                                        color: AppColors.red),
                                  ),
                                  child: const Text('Reset Progres Lokal'),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 24),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.only(top: 14),
                            decoration: const BoxDecoration(
                              border:
                                  Border(top: BorderSide(color: AppColors.line)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Kontrol Layar Sentuh',
                                    style: AppText.display(20)),
                                const SizedBox(height: 8),
                                const Text(
                                  'D-pad kiri untuk jalan, lompat, dan merunduk. Tombol kanan untuk Pukul, Tendang, dan Tahan. Ketuk kartu jurus di tengah bawah saat bertanda Siap.',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    height: 1.5,
                                    color: AppColors.muted,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                Text('Kombo Tiga Serangan',
                                    style: AppText.display(20)),
                                const SizedBox(height: 8),
                                for (final id in comboOrder)
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 6),
                                    child: Wrap(
                                      spacing: 10,
                                      runSpacing: 4,
                                      crossAxisAlignment:
                                          WrapCrossAlignment.center,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 8, vertical: 3),
                                          decoration: BoxDecoration(
                                            color: AppColors.cardAlt,
                                            border: Border.all(
                                                color: AppColors.line),
                                          ),
                                          child: Text(
                                            meleeCombos[id]!
                                                .moves
                                                .map((m) => m == MeleeMove.punch
                                                    ? 'Pukul'
                                                    : 'Tendang')
                                                .join(' · '),
                                            style: const TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.gold,
                                            ),
                                          ),
                                        ),
                                        Text(
                                          meleeCombos[id]!.name,
                                          style: const TextStyle(
                                            fontSize: 12.5,
                                            color: AppColors.paper,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ],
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

class _SettingRowButton extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback onTap;

  const _SettingRowButton({
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.cardAlt,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 52),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.line),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: const TextStyle(fontSize: 13, color: AppColors.paper),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  color: AppColors.gold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
