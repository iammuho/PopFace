import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'game_constants.dart';
import 'popface_game.dart';

class PlayerComponent extends PositionComponent with HasGameRef<PopFaceGame> {
  BallColor activeColor;
  int hp;

  // auto-pilot power-up active
  bool autoPilotActive = false;

  // target X for smooth follow
  double _targetX = 0;

  static const double _followSpeed = 18.0; // lerp factor per second

  PlayerComponent({
    required this.activeColor,
    required this.hp,
    required Vector2 position,
  }) : super(
         position: position,
         size: Vector2.all(kPlayerRadius * 2),
         anchor: Anchor.center,
       );

  @override
  Future<void> onLoad() async {
    super.onLoad();
    _targetX = position.x;
  }

  void moveTo(double x) {
    _targetX = x.clamp(kPlayerRadius, gameRef.size.x - kPlayerRadius);
  }

  void cycleColor(List<BallColor> availableColors) {
    final idx = availableColors.indexOf(activeColor);
    activeColor = availableColors[(idx + 1) % availableColors.length];
  }

  @override
  void update(double dt) {
    super.update(dt);
    // Smooth follow
    position.x += (_targetX - position.x) * _followSpeed * dt;
  }

  @override
  void render(Canvas canvas) {
    final r = kPlayerRadius;
    final center = Offset(r, r);
    final color = activeColor.color;

    // ── Body ────────────────────────────────────────────────────────────────
    final bodyPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.3, -0.35),
        radius: 0.85,
        colors: [
          Color.lerp(color, Colors.white, 0.45)!,
          color,
          Color.lerp(color, Colors.black, 0.2)!,
        ],
        stops: const [0.0, 0.55, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: r));

    canvas.drawCircle(center, r, bodyPaint);

    // ── Gloss ────────────────────────────────────────────────────────────────
    canvas.drawCircle(
      Offset(center.dx - r * 0.22, center.dy - r * 0.28),
      r * 0.35,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.white.withValues(alpha: 0.6),
            Colors.white.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: r)),
    );

    // ── Face expression based on HP ─────────────────────────────────────────
    _drawFace(canvas, center, r);

    // ── Auto-pilot aura ──────────────────────────────────────────────────────
    if (autoPilotActive) {
      canvas.drawCircle(
        center,
        r + 8,
        Paint()
          ..color = Colors.yellowAccent.withValues(alpha: 0.45)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5,
      );
      canvas.drawCircle(
        center,
        r + 14,
        Paint()
          ..color = Colors.yellowAccent.withValues(alpha: 0.2)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
    }
  }

  void _drawFace(Canvas canvas, Offset center, double r) {
    // Eyes
    _drawEye(
      canvas,
      Offset(center.dx - r * 0.28, center.dy - r * 0.15),
      r * 0.13,
    );
    _drawEye(
      canvas,
      Offset(center.dx + r * 0.28, center.dy - r * 0.15),
      r * 0.13,
    );

    if (hp >= 3) {
      // Happy smile
      _drawSmile(canvas, center, r, frown: false, width: 0.55);
    } else if (hp == 2) {
      // Slightly nervous — smaller smile
      _drawSmile(canvas, center, r, frown: false, width: 0.35);
      // small sweat drop
      _drawSweat(canvas, Offset(center.dx + r * 0.42, center.dy - r * 0.08), r);
    } else {
      // Hurt — frown + bandage + tears
      _drawSmile(canvas, center, r, frown: true, width: 0.35);
      _drawBandage(canvas, center, r);
      _drawTear(canvas, Offset(center.dx - r * 0.28, center.dy - r * 0.05), r);
      _drawTear(canvas, Offset(center.dx + r * 0.28, center.dy - r * 0.05), r);
    }

    // Rosy cheeks
    final cheekPaint = Paint()
      ..color = const Color(0xFFFF8A80).withValues(alpha: 0.5);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(center.dx - r * 0.5, center.dy + r * 0.1),
        width: r * 0.36,
        height: r * 0.18,
      ),
      cheekPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(center.dx + r * 0.5, center.dy + r * 0.1),
        width: r * 0.36,
        height: r * 0.18,
      ),
      cheekPaint,
    );
  }

  void _drawEye(Canvas canvas, Offset center, double r) {
    canvas.drawCircle(center, r, Paint()..color = Colors.white);
    canvas.drawCircle(
      Offset(center.dx + r * 0.1, center.dy + r * 0.1),
      r * 0.55,
      Paint()..color = const Color(0xFF212121),
    );
    canvas.drawCircle(
      Offset(center.dx - r * 0.05, center.dy - r * 0.1),
      r * 0.22,
      Paint()..color = Colors.white,
    );
  }

  void _drawSmile(
    Canvas canvas,
    Offset center,
    double r, {
    required bool frown,
    required double width,
  }) {
    final paint = Paint()
      ..color = const Color(0xFF212121)
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.09
      ..strokeCap = StrokeCap.round;
    final path = Path();
    final hw = r * width;
    final depth = frown ? -r * 0.22 : r * 0.28;
    path.moveTo(center.dx - hw, center.dy + r * 0.22);
    path.quadraticBezierTo(
      center.dx,
      center.dy + r * 0.22 + depth,
      center.dx + hw,
      center.dy + r * 0.22,
    );
    canvas.drawPath(path, paint);
  }

  void _drawBandage(Canvas canvas, Offset center, double r) {
    // White strip across forehead area
    final bgPaint = Paint()..color = Colors.white;
    final borderPaint = Paint()
      ..color = const Color(0xFFBBBBBB)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final rect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(center.dx + r * 0.1, center.dy - r * 0.35),
        width: r * 0.7,
        height: r * 0.2,
      ),
      const Radius.circular(4),
    );
    canvas.drawRRect(rect, bgPaint);
    canvas.drawRRect(rect, borderPaint);
    // cross marks
    final crossPaint = Paint()
      ..color = const Color(0xFFFFCDD2)
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    for (var i = -1; i <= 1; i += 2) {
      canvas.drawLine(
        Offset(
          center.dx + r * 0.1 + i * r * 0.1,
          center.dy - r * 0.35 - r * 0.05,
        ),
        Offset(
          center.dx + r * 0.1 + i * r * 0.1,
          center.dy - r * 0.35 + r * 0.05,
        ),
        crossPaint,
      );
    }
  }

  void _drawTear(Canvas canvas, Offset start, double r) {
    final paint = Paint()
      ..color = const Color(0xFF64B5F6).withValues(alpha: 0.8);
    final path = Path();
    path.moveTo(start.dx, start.dy);
    path.quadraticBezierTo(
      start.dx - r * 0.06,
      start.dy + r * 0.2,
      start.dx,
      start.dy + r * 0.25,
    );
    path.quadraticBezierTo(
      start.dx + r * 0.06,
      start.dy + r * 0.2,
      start.dx,
      start.dy,
    );
    canvas.drawPath(path, paint);
  }

  void _drawSweat(Canvas canvas, Offset pos, double r) {
    final paint = Paint()
      ..color = const Color(0xFF64B5F6).withValues(alpha: 0.8);
    final path = Path();
    path.moveTo(pos.dx, pos.dy);
    path.quadraticBezierTo(
      pos.dx - r * 0.05,
      pos.dy + r * 0.15,
      pos.dx,
      pos.dy + r * 0.18,
    );
    path.quadraticBezierTo(
      pos.dx + r * 0.05,
      pos.dy + r * 0.15,
      pos.dx,
      pos.dy,
    );
    canvas.drawPath(path, paint);
  }

  // Approximate collision circle
  double get collisionRadius => kPlayerRadius * 0.85;
  Offset get centerOffset => Offset(position.x, position.y);
}
