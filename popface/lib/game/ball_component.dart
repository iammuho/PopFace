import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'game_constants.dart';
import 'popface_game.dart';

class BallComponent extends PositionComponent with HasGameRef<PopFaceGame> {
  final BallColor ballColor;
  final PowerUpType? powerUp; // null = normal ball

  final double _speed;

  BallComponent({
    required this.ballColor,
    required this.powerUp,
    required Vector2 position,
    required double speed,
  }) : _speed = speed,
       super(
         position: position,
         size: Vector2.all(kBallRadius * 2),
         anchor: Anchor.center,
       );

  bool get isPowerUp => powerUp != null;

  @override
  void update(double dt) {
    super.update(dt);
    final depthProgress = (position.y / gameRef.size.y).clamp(0.0, 1.0);
    final depthBoost = 1.0 + depthProgress * 0.35;
    position.y += (_speed * depthBoost) * dt;
    // Remove if off-screen
    if (position.y > gameRef.size.y + kBallRadius * 2) {
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    if (isPowerUp) {
      _renderPowerUp(canvas);
    } else {
      _renderColorBall(canvas, ballColor.color);
    }
  }

  void _renderColorBall(Canvas canvas, Color color) {
    final r = kBallRadius;
    final center = Offset(r, r);

    // Body
    canvas.drawCircle(
      center,
      r,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.3, -0.35),
          radius: 0.85,
          colors: [
            Color.lerp(color, Colors.white, 0.4)!,
            color,
            Color.lerp(color, Colors.black, 0.2)!,
          ],
          stops: const [0.0, 0.55, 1.0],
        ).createShader(Rect.fromCircle(center: center, radius: r)),
    );

    // Gloss
    canvas.drawCircle(
      Offset(center.dx - r * 0.2, center.dy - r * 0.25),
      r * 0.32,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.white.withValues(alpha: 0.55),
            Colors.white.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: r)),
    );
  }

  void _renderPowerUp(Canvas canvas) {
    final r = kBallRadius;
    final center = Offset(r, r);

    // Use the ball's own color as background (same as normal balls)
    final bgColor = ballColor.color;

    // Draw colored ball body (same shader as normal balls)
    canvas.drawCircle(
      center,
      r,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.3, -0.35),
          radius: 0.85,
          colors: [
            Color.lerp(bgColor, Colors.white, 0.4)!,
            bgColor,
            Color.lerp(bgColor, Colors.black, 0.2)!,
          ],
          stops: const [0.0, 0.55, 1.0],
        ).createShader(Rect.fromCircle(center: center, radius: r)),
    );

    // Gloss (same as normal balls)
    canvas.drawCircle(
      Offset(center.dx - r * 0.2, center.dy - r * 0.25),
      r * 0.32,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.white.withValues(alpha: 0.55),
            Colors.white.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: r)),
    );

    // White border ring
    canvas.drawCircle(
      center,
      r - 3,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );

    // Determine icon for this power-up
    final IconData iconData;
    switch (powerUp!) {
      case PowerUpType.autoPilot:
        iconData = Icons.bolt;
        break;
      case PowerUpType.heal:
        iconData = Icons.favorite;
        break;
      case PowerUpType.rainbow:
        iconData = Icons.auto_awesome;
        break;
      case PowerUpType.shield:
        iconData = Icons.shield;
        break;
      case PowerUpType.vortex:
        iconData = Icons.rotate_right;
        break;
    }

    // Icon — draw using TextPainter with icon font
    final tp = TextPainter(
      text: TextSpan(
        text: String.fromCharCode(iconData.codePoint),
        style: TextStyle(
          fontFamily: iconData.fontFamily,
          package: iconData.fontPackage,
          fontSize: r * 1.0,
          color: Colors.white,
          shadows: const [Shadow(color: Color(0x66000000), blurRadius: 4)],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(
      canvas,
      Offset(center.dx - tp.width / 2, center.dy - tp.height / 2),
    );
  }

  Offset get centerOffset => Offset(position.x, position.y);
  double get collisionRadius => kBallRadius * 0.9;
}
