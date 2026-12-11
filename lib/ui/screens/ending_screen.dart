import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../game/engine/data.dart';
import '../../game/engine/types.dart';
import '../theme.dart';
import '../widgets/buttons.dart';

class EndingScreen extends StatelessWidget {
  final FighterId player;
  final VoidCallback onReturnHome;

  const EndingScreen({
    super.key,
    required this.player,
    required this.onReturnHome,
  });

  Future<void> _openLink(String href) async {
    final uri = Uri.tryParse(href);
    if (uri == null) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.ink,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset('assets/game/stages/kualanamu.png', fit: BoxFit.cover),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  const Color(0xC910151B),
                  const Color(0xF410151B),
                ],
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('LIMA TITIK / TAMAT', style: AppText.eyebrow),
                    const SizedBox(height: 4),
                    RichText(
                      text: TextSpan(
                        style: AppText.display(50),
                        children: const [
                          TextSpan(text: 'Gema '),
                          TextSpan(
                            text: 'mereda.',
                            style: TextStyle(color: AppColors.gold),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      endings[player]!,
                      style: const TextStyle(
                        fontSize: 14.5,
                        height: 1.5,
                        color: AppColors.paper,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.only(top: 12),
                      decoration: const BoxDecoration(
                        border: Border(
                          top: BorderSide(color: Color(0xA8E6BB79)),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'KREDIT GAME',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 2.0,
                              color: Color(0xFFE6BB79),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(gameCredits.name, style: AppText.display(26)),
                          Text(
                            gameCredits.role,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFFD5D0C6),
                            ),
                          ),
                          const SizedBox(height: 10),
                          GridView.count(
                            crossAxisCount: 2,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            childAspectRatio: 4.8,
                            crossAxisSpacing: 8,
                            mainAxisSpacing: 8,
                            children: [
                              for (final link in gameCredits.links)
                                Material(
                                  color: const Color(0xCF121A23),
                                  child: InkWell(
                                    onTap: () => _openLink(link.href),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10),
                                      decoration: BoxDecoration(
                                        border: Border.all(
                                          color: Colors.white
                                              .withValues(alpha: 0.33),
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            link.label,
                                            style: const TextStyle(
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w800,
                                              color: Color(0xFFFFF7E8),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Flexible(
                                            child: Text(
                                              link.detail,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontSize: 11,
                                                color: Color(0xFFD3CBBD),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    ArcadePrimaryButton(
                      label: 'Kembali ke Menu',
                      onPressed: onReturnHome,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
