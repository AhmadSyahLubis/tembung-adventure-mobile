import 'package:flutter/material.dart';
import '../../services/audio_service.dart';
import '../theme.dart';
import '../widgets/buttons.dart';

class HomeScreen extends StatelessWidget {
  final LobbyPlayback lobbyPlayback;
  final VoidCallback onToggleSound;
  final VoidCallback onOpenSettings;
  final VoidCallback onStartStory;

  const HomeScreen({
    super.key,
    required this.lobbyPlayback,
    required this.onToggleSound,
    required this.onOpenSettings,
    required this.onStartStory,
  });

  String get _soundLabel {
    switch (lobbyPlayback) {
      case LobbyPlayback.playing:
        return 'Matikan suara';
      case LobbyPlayback.loading:
        return 'Memuat lagu…';
      case LobbyPlayback.unavailable:
        return 'Coba putar lagi';
      case LobbyPlayback.idle:
        return 'Putar lagu';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF241A16),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/game/home/simpang-beo-cover.png',
            fit: BoxFit.cover,
            alignment: const Alignment(0.22, 0),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  const Color(0xFF16100D).withValues(alpha: 0.92),
                  const Color(0xFF16100D).withValues(alpha: 0.62),
                  const Color(0xFF16100D).withValues(alpha: 0.16),
                ],
              ),
            ),
          ),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          border: Border.all(
                              color: AppColors.paperWarm.withValues(alpha: 0.4)),
                          color: const Color(0x9916100D),
                        ),
                        child: Text(
                          'TA',
                          style: AppText.display(18, color: AppColors.gold),
                        ),
                      ),
                      Row(
                        children: [
                          _HomeNavChip(
                            icon: lobbyPlayback == LobbyPlayback.playing
                                ? Icons.music_note_rounded
                                : Icons.music_off_rounded,
                            label: _soundLabel,
                            onTap: onToggleSound,
                          ),
                          const SizedBox(width: 8),
                          _HomeNavChip(
                            icon: Icons.settings_outlined,
                            label: 'Pengaturan',
                            onTap: onOpenSettings,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(28, 4, 28, 16),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        return SingleChildScrollView(
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minHeight: constraints.maxHeight,
                              maxWidth: 460,
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'DELI SERDANG',
                                  style: AppText.eyebrow,
                                ),
                                const SizedBox(height: 6),
                                RichText(
                                  text: TextSpan(
                                    style: AppText.display(52,
                                        color: AppColors.paperWarm),
                                    children: const [
                                      TextSpan(text: 'Tembung '),
                                      TextSpan(
                                        text: 'Adventure',
                                        style: TextStyle(
                                          color: Color(0xFFF4A64E),
                                          fontStyle: FontStyle.normal,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 10),
                                const Text(
                                  'Ayo keliling Tembung dan sekitarnya. Ikuti petunjuk dari tugu beo sampai Kualanamu.',
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    height: 1.45,
                                    color: Color(0xFFE7DEC9),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                ArcadePrimaryButton(
                                  label: 'Mulai Cerita',
                                  onPressed: onStartStory,
                                ),
                                const SizedBox(height: 10),
                                const Text(
                                  'Mode Offline · Kontrol Layar Sentuh · Progres Lokal',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: AppColors.muted,
                                    letterSpacing: 0.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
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

class _HomeNavChip extends StatelessWidget {
  final IconData? icon;
  final String label;
  final VoidCallback onTap;

  const _HomeNavChip({this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xCC16100D),
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 40),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
          ),
          alignment: Alignment.center,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 15, color: AppColors.paperWarm),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.paperWarm,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
