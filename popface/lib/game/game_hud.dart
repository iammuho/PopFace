import 'package:flutter/material.dart';
import 'game_constants.dart';
import 'popface_game.dart';

class GameHud extends StatelessWidget {
  final PopFaceGame game;
  const GameHud({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: game.scoreNotifier,
      builder: (_, score, __) {
        return ValueListenableBuilder<int>(
          valueListenable: game.hpNotifier,
          builder: (_, hp, __) {
            return ValueListenableBuilder<double>(
              valueListenable: game.autoPilotNotifier,
              builder: (_, autoPilot, __) {
                return ValueListenableBuilder<double>(
                  valueListenable: game.rainbowNotifier,
                  builder: (_, rainbow, __) {
                    return ValueListenableBuilder<double>(
                      valueListenable: game.vortexNotifier,
                      builder: (_, vortex, __) {
                        return ValueListenableBuilder<bool>(
                          valueListenable: game.shieldNotifier,
                          builder: (_, shield, __) {
                            return _HudLayout(
                              score: score,
                              hp: hp,
                              autoPilotSecondsLeft: autoPilot,
                              rainbowSecondsLeft: rainbow,
                              vortexSecondsLeft: vortex,
                              shieldActive: shield,
                            );
                          },
                        );
                      },
                    );
                  },
                );
              },
            );
          },
        );
      },
    );
  }
}

class _HudLayout extends StatelessWidget {
  final int score;
  final int hp;
  final double autoPilotSecondsLeft;
  final double rainbowSecondsLeft;
  final double vortexSecondsLeft;
  final bool shieldActive;

  const _HudLayout({
    required this.score,
    required this.hp,
    required this.autoPilotSecondsLeft,
    required this.rainbowSecondsLeft,
    required this.vortexSecondsLeft,
    required this.shieldActive,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Top bar ──────────────────────────────────────────────────────
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  _HudHearts(hp: hp),
                  const Spacer(),
                  // Score
                  Text(
                    '$score',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: 1,
                      shadows: [
                        Shadow(color: Color(0x88000000), blurRadius: 4),
                      ],
                    ),
                  ),
                  const Spacer(),
                ],
              ),
            ),

            // ── Power-up indicators ─────────────────────────────────────────
            if (autoPilotSecondsLeft > 0 ||
                rainbowSecondsLeft > 0 ||
                vortexSecondsLeft > 0 ||
                shieldActive) ...[
              const SizedBox(height: 8),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 6,
                runSpacing: 6,
                children: [
                  if (autoPilotSecondsLeft > 0)
                    _PowerUpBar(
                      icon: Icons.bolt,
                      label: 'AUTO',
                      seconds: autoPilotSecondsLeft,
                      maxSeconds: kAutoPilotDuration,
                      color: PowerUpType.autoPilot.accentColor,
                    ),
                  if (rainbowSecondsLeft > 0)
                    _PowerUpBar(
                      icon: Icons.auto_awesome,
                      label: 'RAINBOW',
                      seconds: rainbowSecondsLeft,
                      maxSeconds: kRainbowDuration,
                      color: PowerUpType.rainbow.accentColor,
                    ),
                  if (vortexSecondsLeft > 0)
                    _PowerUpBar(
                      icon: Icons.rotate_right,
                      label: 'VORTEX',
                      seconds: vortexSecondsLeft,
                      maxSeconds: kVortexDuration,
                      color: PowerUpType.vortex.accentColor,
                    ),
                  if (shieldActive)
                    _PowerUpBar(
                      icon: Icons.shield,
                      label: 'SHIELD',
                      seconds: null,
                      maxSeconds: null,
                      color: PowerUpType.shield.accentColor,
                    ),
                ],
              ),
            ],

            const Spacer(),
          ],
        ),
      ),
    );
  }
}

class _HudHearts extends StatelessWidget {
  final int hp;

  const _HudHearts({required this.hp});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(kMaxHp, (index) {
        final isAlive = index < hp;
        return Padding(
          padding: EdgeInsets.only(right: index == kMaxHp - 1 ? 0 : 4),
          child: Icon(
            isAlive ? Icons.favorite : Icons.favorite_border,
            size: 18,
            color: isAlive
                ? const Color(0xFFFF5C8A)
                : Colors.white.withValues(alpha: 0.45),
          ),
        );
      }),
    );
  }
}

class _PowerUpBar extends StatelessWidget {
  final IconData icon;
  final String label;
  final double? seconds; // null = indefinite (shield)
  final double? maxSeconds; // null = indefinite
  final Color color;

  const _PowerUpBar({
    required this.icon,
    required this.label,
    required this.seconds,
    required this.maxSeconds,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final progress = (seconds != null && maxSeconds != null)
        ? (seconds! / maxSeconds!).clamp(0.0, 1.0)
        : 1.0;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.7), width: 1.5),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 14, color: color),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: color,
                  letterSpacing: 0.5,
                ),
              ),
              if (seconds != null) ...[
                const SizedBox(width: 4),
                Text(
                  '${seconds!.toStringAsFixed(1)}s',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: color.withValues(alpha: 0.85),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 4),
          // Duration bar
          SizedBox(
            width: 80,
            height: 4,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: Stack(
                children: [
                  Container(color: Colors.white.withValues(alpha: 0.15)),
                  FractionallySizedBox(
                    widthFactor: progress,
                    child: Container(
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(2),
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
