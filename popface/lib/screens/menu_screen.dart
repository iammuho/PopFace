import 'dart:math';

import 'package:flutter/material.dart';
import 'package:popface/game/popface_game.dart';
import 'package:popface/screens/game_screen.dart';

// ---------------------------------------------------------------------------
// Menu Screen
// ---------------------------------------------------------------------------
class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> with TickerProviderStateMixin {
  late AnimationController _bounceController;
  late Animation<double> _bounceAnimation;

  late AnimationController _confettiController;

  static const int _highScore = 15200;

  @override
  void initState() {
    super.initState();

    _bounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);

    _bounceAnimation = Tween<double>(begin: -10, end: 10).animate(
      CurvedAnimation(parent: _bounceController, curve: Curves.easeInOut),
    );

    _confettiController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
  }

  @override
  void dispose() {
    _bounceController.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  void _startGame() {
    final game = PopFaceGame();
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (_, animation, __) => GameScreen(game: game),
        transitionsBuilder: (_, animation, __, child) =>
            FadeTransition(opacity: animation, child: child),
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // ── Background ──────────────────────────────────────────────────
          const _Background(),

          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 32),

                // ── POPFACE title ──────────────────────────────────────────
                const _PopFaceTitle(),

                const SizedBox(height: 28),

                // ── Mascot + confetti ──────────────────────────────────────
                SizedBox(
                  height: 200,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // confetti
                      AnimatedBuilder(
                        animation: _confettiController,
                        builder: (_, __) => CustomPaint(
                          size: const Size(200, 200),
                          painter: _ConfettiPainter(_confettiController.value),
                        ),
                      ),
                      // shadow
                      Positioned(
                        bottom: 12,
                        child: Container(
                          width: 100,
                          height: 18,
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(50),
                          ),
                        ),
                      ),
                      // bouncing ball face
                      AnimatedBuilder(
                        animation: _bounceAnimation,
                        builder: (_, __) => Transform.translate(
                          offset: Offset(0, _bounceAnimation.value),
                          child: const _MascotBall(size: 140),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 28),

                // ── OYNA button ────────────────────────────────────────────
                _PlayButton(onTap: _startGame),

                const SizedBox(height: 22),

                // ── High score ─────────────────────────────────────────────
                Text(
                  'HIGH SCORE: ${_formatScore(_highScore)}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    shadows: [
                      Shadow(
                        color: Color(0x88000000),
                        blurRadius: 4,
                        offset: Offset(1, 2),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 22),

                // ── AYARLAR / SKINLER ──────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Row(
                    children: [
                      Expanded(
                        child: _SecondaryButton(
                          label: 'SETTINGS',
                          icon: Icons.settings_rounded,
                          gradient: const LinearGradient(
                            colors: [Color(0xFF22C55E), Color(0xFF16A34A)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          shadowColor: const Color(0xFF16A34A),
                          onTap: () {},
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _SecondaryButton(
                          label: 'SKINS',
                          icon: Icons.theater_comedy_rounded,
                          gradient: const LinearGradient(
                            colors: [Color(0xFFA855F7), Color(0xFF7C3AED)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          shadowColor: const Color(0xFF7C3AED),
                          onTap: () {},
                        ),
                      ),
                    ],
                  ),
                ),

                const Spacer(),

                // ── Bottom tab bar ─────────────────────────────────────────
                const _BottomBar(),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatScore(int score) {
    if (score >= 1000) {
      return '${(score ~/ 1000)},${(score % 1000).toString().padLeft(3, '0')}';
    }
    return score.toString();
  }
}

// ---------------------------------------------------------------------------
// Background
// ---------------------------------------------------------------------------
class _Background extends StatelessWidget {
  const _Background();

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return SizedBox.expand(
      child: Stack(
        children: [
          // gradient base
          Container(
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(0, -0.1),
                radius: 1.2,
                colors: [
                  Color(0xFFFFF9C4),
                  Color(0xFFB2EBF2),
                  Color(0xFFB2EBF2),
                ],
              ),
            ),
          ),
          // top-right yellow ball
          Positioned(
            top: -30,
            right: size.width * 0.25,
            child: _BigBall(color: const Color(0xFFFDD835), size: 110),
          ),
          // top-right green ball
          Positioned(
            top: size.height * 0.05,
            right: -30,
            child: _BigBall(color: const Color(0xFF66BB6A), size: 130),
          ),
          // left mid red/orange ball
          Positioned(
            top: size.height * 0.5,
            left: -50,
            child: _BigBall(color: const Color(0xFFEF5350), size: 160),
          ),
          // bottom-left blue small ball
          Positioned(
            bottom: size.height * 0.12,
            left: size.width * 0.05,
            child: _BigBall(color: const Color(0xFF42A5F5), size: 70),
          ),
          // bottom-right green ball
          Positioned(
            bottom: size.height * 0.08,
            right: -20,
            child: _BigBall(color: const Color(0xFF66BB6A), size: 100),
          ),
          // top-left blue ball
          Positioned(
            top: size.height * 0.1,
            left: -20,
            child: _BigBall(color: const Color(0xFF42A5F5), size: 90),
          ),
        ],
      ),
    );
  }
}

class _BigBall extends StatelessWidget {
  final Color color;
  final double size;
  const _BigBall({required this.color, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          center: const Alignment(-0.3, -0.3),
          radius: 0.8,
          colors: [
            Color.lerp(color, Colors.white, 0.35)!,
            color,
            Color.lerp(color, Colors.black, 0.15)!,
          ],
          stops: const [0.0, 0.6, 1.0],
        ),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.35),
            blurRadius: 16,
            offset: const Offset(4, 6),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// POPFACE title — each letter coloured + white outline
// ---------------------------------------------------------------------------
class _PopFaceTitle extends StatelessWidget {
  const _PopFaceTitle();

  static const _letters = [
    ('P', Color(0xFF1E88E5)),
    ('O', Color(0xFFFF7043)),
    ('P', Color(0xFFE53935)),
    ('F', Color(0xFFE53935)),
    ('A', Color(0xFF43A047)),
    ('C', Color(0xFF1E88E5)),
    ('E', Color(0xFF43A047)),
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: _letters
          .map((e) => _OutlinedLetter(letter: e.$1, color: e.$2))
          .toList(),
    );
  }
}

class _OutlinedLetter extends StatelessWidget {
  final String letter;
  final Color color;
  const _OutlinedLetter({required this.letter, required this.color});

  @override
  Widget build(BuildContext context) {
    const fontSize = 60.0;
    const strokeWidth = 6.0;
    final style = TextStyle(
      fontSize: fontSize,
      fontWeight: FontWeight.w900,
      height: 1,
    );
    return Stack(
      children: [
        // stroke layer
        Text(
          letter,
          style: style.copyWith(
            foreground: Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = strokeWidth
              ..strokeJoin = StrokeJoin.round
              ..color = Colors.white,
          ),
        ),
        // fill layer
        Text(
          letter,
          style: style.copyWith(
            foreground: Paint()
              ..shader = LinearGradient(
                colors: [Color.lerp(color, Colors.white, 0.3)!, color],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ).createShader(Rect.fromLTWH(0, 0, fontSize * 0.7, fontSize)),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Mascot ball — blue glossy circle with face
// ---------------------------------------------------------------------------
class _MascotBall extends StatelessWidget {
  final double size;
  const _MascotBall({required this.size});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(size: Size(size, size), painter: _MascotPainter());
  }
}

class _MascotPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width / 2;
    final center = Offset(r, r);

    // ── Body ────────────────────────────────────────────────────────────────
    final bodyPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.3, -0.35),
        radius: 0.85,
        colors: const [Color(0xFF90CAF9), Color(0xFF1E88E5), Color(0xFF1565C0)],
        stops: const [0.0, 0.55, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: r));

    canvas.drawCircle(center, r, bodyPaint);

    // ── Gloss highlight ──────────────────────────────────────────────────────
    final glossPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.2, -0.5),
        radius: 0.5,
        colors: [
          Colors.white.withValues(alpha: 0.55),
          Colors.white.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: r));

    canvas.drawCircle(
      Offset(center.dx - r * 0.2, center.dy - r * 0.25),
      r * 0.38,
      glossPaint,
    );

    // ── Eyes ─────────────────────────────────────────────────────────────────
    _drawEye(
      canvas,
      Offset(center.dx - r * 0.28, center.dy - r * 0.18),
      r * 0.14,
    );
    _drawEye(
      canvas,
      Offset(center.dx + r * 0.28, center.dy - r * 0.18),
      r * 0.14,
    );

    // ── Smile ────────────────────────────────────────────────────────────────
    final smilePaint = Paint()
      ..color = const Color(0xFF0D47A1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.09
      ..strokeCap = StrokeCap.round;

    final smilePath = Path();
    smilePath.moveTo(center.dx - r * 0.3, center.dy + r * 0.12);
    smilePath.quadraticBezierTo(
      center.dx,
      center.dy + r * 0.45,
      center.dx + r * 0.3,
      center.dy + r * 0.12,
    );
    canvas.drawPath(smilePath, smilePaint);

    // mouth open fill
    final mouthPaint = Paint()..color = const Color(0xFF8B1A1A);
    final mouthPath = Path();
    mouthPath.moveTo(center.dx - r * 0.28, center.dy + r * 0.15);
    mouthPath.quadraticBezierTo(
      center.dx,
      center.dy + r * 0.44,
      center.dx + r * 0.28,
      center.dy + r * 0.15,
    );
    mouthPath.quadraticBezierTo(
      center.dx,
      center.dy + r * 0.28,
      center.dx - r * 0.28,
      center.dy + r * 0.15,
    );
    canvas.drawPath(mouthPath, mouthPaint);

    // teeth
    final teethPaint = Paint()..color = Colors.white;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(center.dx, center.dy + r * 0.22),
          width: r * 0.42,
          height: r * 0.12,
        ),
        const Radius.circular(4),
      ),
      teethPaint,
    );

    // ── Rosy cheeks ──────────────────────────────────────────────────────────
    final cheekPaint = Paint()
      ..color = const Color(0xFFFF8A80).withValues(alpha: 0.55);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(center.dx - r * 0.5, center.dy + r * 0.08),
        width: r * 0.38,
        height: r * 0.2,
      ),
      cheekPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(center.dx + r * 0.5, center.dy + r * 0.08),
        width: r * 0.38,
        height: r * 0.2,
      ),
      cheekPaint,
    );
  }

  void _drawEye(Canvas canvas, Offset center, double r) {
    // white sclera
    canvas.drawCircle(center, r, Paint()..color = Colors.white);
    // pupil
    canvas.drawCircle(
      Offset(center.dx + r * 0.15, center.dy + r * 0.15),
      r * 0.55,
      Paint()..color = const Color(0xFF0D47A1),
    );
    // shine
    canvas.drawCircle(
      Offset(center.dx - r * 0.05, center.dy - r * 0.15),
      r * 0.25,
      Paint()..color = Colors.white,
    );
    // top eyelash arc
    final lashPaint = Paint()
      ..color = const Color(0xFF0D47A1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.35
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: r * 1.05),
      -pi * 0.85,
      -pi * 0.3,
      false,
      lashPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ---------------------------------------------------------------------------
// Confetti
// ---------------------------------------------------------------------------
class _ConfettiPainter extends CustomPainter {
  final double progress;
  static final _rand = Random(42);
  static final _pieces = List.generate(22, (i) {
    return _ConfettiPiece(
      x: 0.5 + (_rand.nextDouble() - 0.5) * 1.4,
      startY: 0.45 + _rand.nextDouble() * 0.1,
      speed: 0.25 + _rand.nextDouble() * 0.5,
      color: [
        const Color(0xFFFFD600),
        const Color(0xFF1E88E5),
        const Color(0xFFE53935),
        const Color(0xFF43A047),
        const Color(0xFFFF7043),
        const Color(0xFF9C27B0),
      ][i % 6],
      size: 6 + _rand.nextDouble() * 6,
      angle: _rand.nextDouble() * pi,
      isRect: _rand.nextBool(),
    );
  });

  const _ConfettiPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in _pieces) {
      final t = (progress * p.speed + p.x * 0.3) % 1.0;
      final x = p.x * size.width;
      final y = p.startY * size.height - t * size.height * 1.1;
      if (y < -p.size || y > size.height) continue;

      final paint = Paint()..color = p.color.withValues(alpha: 0.85);
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(p.angle + progress * pi * 2);
      if (p.isRect) {
        canvas.drawRect(
          Rect.fromCenter(
            center: Offset.zero,
            width: p.size,
            height: p.size * 0.5,
          ),
          paint,
        );
      } else {
        canvas.drawCircle(Offset.zero, p.size * 0.4, paint);
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.progress != progress;
}

class _ConfettiPiece {
  final double x, startY, speed, size, angle;
  final Color color;
  final bool isRect;
  const _ConfettiPiece({
    required this.x,
    required this.startY,
    required this.speed,
    required this.color,
    required this.size,
    required this.angle,
    required this.isRect,
  });
}

// ---------------------------------------------------------------------------
// OYNA button
// ---------------------------------------------------------------------------
class _PlayButton extends StatefulWidget {
  final VoidCallback onTap;
  const _PlayButton({required this.onTap});

  @override
  State<_PlayButton> createState() => _PlayButtonState();
}

class _PlayButtonState extends State<_PlayButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.95 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: Container(
          width: 240,
          height: 68,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFFFC107), Color(0xFFFF8F00)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: BorderRadius.circular(34),
            border: Border.all(color: const Color(0xFFE65100), width: 3),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFFF8F00).withValues(alpha: 0.55),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
              const BoxShadow(
                color: Color(0xFFFFD54F),
                blurRadius: 0,
                offset: Offset(0, -3),
                spreadRadius: -1,
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // gloss
              Positioned(
                top: 6,
                left: 24,
                right: 24,
                child: Container(
                  height: 14,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.28),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'PLAY ',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: 3,
                      shadows: [
                        Shadow(
                          color: Color(0xAA7f3300),
                          blurRadius: 4,
                          offset: Offset(1, 2),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.play_arrow_rounded, color: Colors.white, size: 30),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Secondary button (SETTINGS / SKINS)
// ---------------------------------------------------------------------------
class _SecondaryButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final LinearGradient gradient;
  final Color shadowColor;
  final VoidCallback onTap;

  const _SecondaryButton({
    required this.label,
    required this.icon,
    required this.gradient,
    required this.shadowColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 54,
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(27),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.3),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: shadowColor.withValues(alpha: 0.45),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 22),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w900,
                color: Colors.white,
                letterSpacing: 1,
                shadows: [
                  Shadow(
                    color: Color(0x88000000),
                    blurRadius: 3,
                    offset: Offset(0, 1),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Bottom tab bar
// ---------------------------------------------------------------------------
class _BottomBar extends StatelessWidget {
  const _BottomBar();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 48),
      child: Container(
        height: 72,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(36),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: _BottomBarItem(
                icon: Icons.shopping_cart_rounded,
                label: 'SHOP',
                onTap: () {},
              ),
            ),
            Container(width: 1, height: 36, color: Colors.black12),
            Expanded(
              child: _BottomBarItem(
                icon: Icons.public_rounded,
                label: 'WORLD LEAGUE',
                onTap: () {},
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BottomBarItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _BottomBarItem({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 28, color: const Color(0xFF555577)),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: Color(0xFF555577),
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}
