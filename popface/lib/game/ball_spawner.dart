import 'dart:math';
import 'package:flame/components.dart';
import 'ball_component.dart';
import 'game_constants.dart';
import 'popface_game.dart';

class BallSpawner extends Component with HasGameRef<PopFaceGame> {
  double _elapsed = 0;
  final _rand = Random();

  @override
  void update(double dt) {
    super.update(dt);
    if (gameRef.isGameOver) return;

    final interval = gameRef.currentDifficulty.spawnInterval;
    _elapsed += dt;

    if (_elapsed >= interval) {
      _elapsed = 0;
      _spawnBall();
    }
  }

  void _spawnBall() {
    final difficulty = gameRef.currentDifficulty;
    final colors = difficulty.colors;
    final speed =
        difficulty.ballSpeed *
        (0.85 + _rand.nextDouble() * 0.3); // ±15% variance

    final x =
        kBallRadius + _rand.nextDouble() * (gameRef.size.x - kBallRadius * 2);

    // Decide power-up
    PowerUpType? powerUp;
    if (_rand.nextDouble() < kPowerUpChance) {
      powerUp = PowerUpType.values[_rand.nextInt(PowerUpType.values.length)];
    }

    final ball = BallComponent(
      ballColor: colors[_rand.nextInt(colors.length)],
      powerUp: powerUp,
      position: Vector2(x, -kBallRadius),
      speed: speed,
    );

    gameRef.add(ball);
  }
}
