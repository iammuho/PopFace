import 'dart:math';
import 'dart:ui';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flame_audio/flame_audio.dart';
import 'package:flutter/material.dart' show ValueNotifier, Color;
import 'package:flutter/painting.dart'
    show Alignment, LinearGradient, TextPainter, TextSpan, TextStyle;
import 'ball_component.dart';
import 'ball_spawner.dart';
import 'game_constants.dart';
import 'game_over_overlay.dart';
import 'player_component.dart';

class PopFaceGame extends FlameGame with TapCallbacks {
  // ── State notifiers (used by Flutter HUD widgets) ──────────────────────────
  final scoreNotifier = ValueNotifier<int>(0);
  final hpNotifier = ValueNotifier<int>(kMaxHp);
  final colorNotifier = ValueNotifier<BallColor>(BallColor.red);
  final nextColorNotifier = ValueNotifier<BallColor?>(null);

  // ── Game state ──────────────────────────────────────────────────────────────
  bool isGameOver = false;
  bool _isRunning = false;

  // ── Power-up timers ─────────────────────────────────────────────────────────
  double autoPilotSecondsLeft = 0;
  double rainbowSecondsLeft = 0;
  double vortexSecondsLeft = 0;
  bool shieldActive = false;

  // ── Power-up notifiers (for HUD) ────────────────────────────────────────────
  final autoPilotNotifier = ValueNotifier<double>(0);
  final rainbowNotifier = ValueNotifier<double>(0);
  final vortexNotifier = ValueNotifier<double>(0);
  final shieldNotifier = ValueNotifier<bool>(false);

  // ── Internal ────────────────────────────────────────────────────────────────
  late PlayerComponent _player;
  late _ColorWallComponent _wall;
  late _NextColorPillComponent _nextPill;
  BallColor _activeColor = BallColor.red;
  final _rand = Random();

  DifficultyLevel get currentDifficulty {
    final score = scoreNotifier.value;
    DifficultyLevel level = kDifficultyLevels.first;
    for (final l in kDifficultyLevels) {
      if (score >= l.minScore) level = l;
    }
    return level;
  }

  @override
  Color backgroundColor() => const Color(0xFF1A1A2E);

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    FlameAudio.audioCache.prefix = 'assets/sounds/';
    await FlameAudio.audioCache.load('background.wav');
    await FlameAudio.audioCache.load('pop.flac');
    await FlameAudio.audioCache.load('fail.aiff');
    FlameAudio.bgm.play('background.wav', volume: 0.5);
    _startGame();
  }

  @override
  void onRemove() {
    FlameAudio.bgm.stop();
    super.onRemove();
  }

  void _startGame() {
    isGameOver = false;
    _isRunning = true;
    scoreNotifier.value = 0;
    hpNotifier.value = kMaxHp;
    autoPilotSecondsLeft = 0;
    rainbowSecondsLeft = 0;
    vortexSecondsLeft = 0;
    shieldActive = false;
    autoPilotNotifier.value = 0;
    rainbowNotifier.value = 0;
    vortexNotifier.value = 0;
    shieldNotifier.value = false;

    final initialColor = BallColor.red;
    _activeColor = initialColor;
    colorNotifier.value = initialColor;
    final initialColors = currentDifficulty.colors;
    final initialIdx = initialColors.indexOf(initialColor);
    final initialNextColor =
        initialColors[(initialIdx + 1) % initialColors.length];
    nextColorNotifier.value = initialNextColor;

    const nextPillW = 68.0;
    const wallGap = 10.0;
    final totalW = size.x * 0.92;
    final mainW = totalW - nextPillW - wallGap;
    final leftEdge = (size.x - totalW) / 2;

    _wall = _ColorWallComponent(
      color: initialColor.color,
      position: Vector2(leftEdge + mainW / 2, size.y - 31),
      size: Vector2(mainW, 26),
    );
    add(_wall);

    _nextPill = _NextColorPillComponent(
      color: initialNextColor.color,
      position: Vector2(
        leftEdge + mainW + wallGap + nextPillW / 2,
        size.y - 31,
      ),
      size: Vector2(nextPillW, 26),
    );
    add(_nextPill);

    _player = PlayerComponent(
      activeColor: initialColor,
      hp: kMaxHp,
      position: Vector2(size.x / 2, size.y - 82),
    );
    add(_player);
    add(BallSpawner());
  }

  void restartGame() {
    // Remove all balls and spawner
    removeWhere(
      (c) =>
          c is BallComponent ||
          c is BallSpawner ||
          c is PlayerComponent ||
          c is _ColorWallComponent ||
          c is _NextColorPillComponent,
    );
    overlays.remove(GameOverOverlay.overlayKey);
    _startGame();
  }

  // ── Input ────────────────────────────────────────────────────────────────────
  @override
  void onTapDown(TapDownEvent event) {
    if (!_isRunning) return;
    // Tap only switches wall color.
    final availableColors = currentDifficulty.colors;
    final idx = availableColors.indexOf(_activeColor);
    _activeColor = availableColors[(idx + 1) % availableColors.length];
    _wall.setColor(_activeColor.color);
    _player.activeColor = _activeColor;
    colorNotifier.value = _activeColor;
    _updateNextColor();
  }

  void _updateNextColor([BallColor? currentColor]) {
    final colors = currentDifficulty.colors;
    final active = currentColor ?? _activeColor;
    final idx = colors.indexOf(active);
    final nextColor = colors[(idx + 1) % colors.length];
    nextColorNotifier.value = nextColor;
    _nextPill.setColor(nextColor.color);
  }

  // ── Update loop ──────────────────────────────────────────────────────────────
  @override
  void update(double dt) {
    super.update(dt);
    if (!_isRunning || isGameOver) return;

    // Power-up timers
    if (autoPilotSecondsLeft > 0) {
      autoPilotSecondsLeft = (autoPilotSecondsLeft - dt).clamp(
        0,
        double.infinity,
      );
      autoPilotNotifier.value = autoPilotSecondsLeft;
      if (autoPilotSecondsLeft == 0) _player.autoPilotActive = false;
    }

    if (rainbowSecondsLeft > 0) {
      rainbowSecondsLeft = (rainbowSecondsLeft - dt).clamp(0, double.infinity);
      rainbowNotifier.value = rainbowSecondsLeft;
    }

    if (vortexSecondsLeft > 0) {
      vortexSecondsLeft = (vortexSecondsLeft - dt).clamp(0, double.infinity);
      vortexNotifier.value = vortexSecondsLeft;
      // Attract all falling balls horizontally toward player's X
      final playerX = _player.position.x;
      for (final ball in children.whereType<BallComponent>()) {
        final dx = playerX - ball.position.x;
        ball.position.x += dx * dt * 2.5;
      }
    }

    // Keep player colour in sync with difficulty pool
    final availableColors = currentDifficulty.colors;
    if (!availableColors.contains(_activeColor)) {
      _activeColor = availableColors.first;
      _wall.setColor(_activeColor.color);
      _player.activeColor = _activeColor;
      colorNotifier.value = _activeColor;
    }

    // Keep NEXT preview accurate as difficulty color pool changes.
    _updateNextColor();

    // Collision detection
    _checkCollisions();
  }

  void _checkCollisions() {
    final wallTopY = _wall.topY;
    final balls = children.whereType<BallComponent>().toList();
    for (final ball in balls) {
      if (ball.position.y + ball.collisionRadius >= wallTopY) {
        _handleCollision(ball);
      }
    }
  }

  void _handleCollision(BallComponent ball) {
    final isMatch =
        autoPilotSecondsLeft > 0 ||
        rainbowSecondsLeft > 0 ||
        _activeColor == ball.ballColor;

    if (isMatch) {
      // Pop!
      scoreNotifier.value += kScorePerPop;
      if (ball.isPowerUp) _applyPowerUp(ball.powerUp!);
      _triggerPopEffect(ball);
    } else {
      // Shield absorbs one wrong hit
      if (shieldActive) {
        shieldActive = false;
        shieldNotifier.value = false;
        _triggerHurtEffect(); // visual feedback but no HP loss
      } else {
        // Hurt!
        FlameAudio.play('fail.aiff');
        hpNotifier.value = (hpNotifier.value - 1).clamp(0, kMaxHp);
        _player.hp = hpNotifier.value;
        _triggerHurtEffect();
      }
    }

    ball.removeFromParent();

    if (hpNotifier.value <= 0) {
      _triggerGameOver();
    }
  }

  void _applyPowerUp(PowerUpType type) {
    switch (type) {
      case PowerUpType.autoPilot:
        autoPilotSecondsLeft = kAutoPilotDuration;
        autoPilotNotifier.value = kAutoPilotDuration;
        _player.autoPilotActive = true;
        break;
      case PowerUpType.heal:
        final newHp = (hpNotifier.value + 1).clamp(0, kMaxHp);
        hpNotifier.value = newHp;
        _player.hp = newHp;
        break;
      case PowerUpType.rainbow:
        rainbowSecondsLeft = kRainbowDuration;
        rainbowNotifier.value = kRainbowDuration;
        break;
      case PowerUpType.shield:
        shieldActive = true;
        shieldNotifier.value = true;
        break;
      case PowerUpType.vortex:
        vortexSecondsLeft = kVortexDuration;
        vortexNotifier.value = kVortexDuration;
        break;
    }
  }

  void _triggerPopEffect(BallComponent ball) {
    // Simple screen flash — full particle system can be added later
    FlameAudio.play('pop.flac');
    _spawnParticles(ball.centerOffset, ball.ballColor.color);
  }

  void _triggerHurtEffect() {
    // Screen shake via camera
    camera.viewfinder.position += Vector2(
      (_rand.nextDouble() - 0.5) * 12,
      (_rand.nextDouble() - 0.5) * 12,
    );
    Future.delayed(const Duration(milliseconds: 80), () {
      camera.viewfinder.position = Vector2.zero();
    });
  }

  void _spawnParticles(Offset center, Color color) {
    // Lightweight burst using short-lived CircleComponents
    for (var i = 0; i < 8; i++) {
      final angle = (i / 8) * 2 * pi;
      final speed = 120.0 + _rand.nextDouble() * 80;
      final velocity = Vector2(cos(angle), sin(angle)) * speed;
      final particle = _BurstParticle(
        position: Vector2(center.dx, center.dy),
        velocity: velocity,
        color: color,
      );
      add(particle);
    }
  }

  void _triggerGameOver() {
    isGameOver = true;
    _isRunning = false;
    overlays.add(GameOverOverlay.overlayKey);
  }
}

class _ColorWallComponent extends PositionComponent {
  Color _color;

  _ColorWallComponent({
    required Color color,
    required Vector2 position,
    required Vector2 size,
  }) : _color = color,
       super(position: position, size: size, anchor: Anchor.center);

  double get topY => position.y - size.y / 2;

  void setColor(Color color) {
    _color = color;
  }

  @override
  void render(Canvas canvas) {
    final rect = Rect.fromLTWH(0, 0, size.x, size.y);
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(12));
    canvas.drawRRect(
      rrect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.lerp(_color, const Color(0xFFFFFFFF), 0.28)!,
            _color,
            Color.lerp(_color, const Color(0xFF000000), 0.12)!,
          ],
        ).createShader(rect),
    );
    canvas.drawRRect(
      rrect,
      Paint()
        ..color = const Color(0xFFFFFFFF).withValues(alpha: 0.65)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }
}

class _NextColorPillComponent extends PositionComponent {
  Color _color;

  _NextColorPillComponent({
    required Color color,
    required Vector2 position,
    required Vector2 size,
  }) : _color = color,
       super(position: position, size: size, anchor: Anchor.center);

  void setColor(Color color) {
    _color = color;
  }

  @override
  void render(Canvas canvas) {
    final rect = Rect.fromLTWH(0, 0, size.x, size.y);
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(12));

    // Fill
    canvas.drawRRect(
      rrect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.lerp(_color, const Color(0xFFFFFFFF), 0.35)!,
            _color,
            Color.lerp(_color, const Color(0xFF000000), 0.1)!,
          ],
        ).createShader(rect),
    );

    // Border
    canvas.drawRRect(
      rrect,
      Paint()
        ..color = const Color(0xFFFFFFFF).withValues(alpha: 0.65)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    // Triangle marker at top-center
    final cx = size.x / 2;
    final markerPath = Path()
      ..moveTo(cx, 3)
      ..lineTo(cx - 5, 10)
      ..lineTo(cx + 5, 10)
      ..close();
    canvas.drawPath(
      markerPath,
      Paint()..color = const Color(0xFFFFFFFF).withValues(alpha: 0.95),
    );

    // NEXT label
    final tp = TextPainter(
      text: const TextSpan(
        text: 'NEXT',
        style: TextStyle(
          color: Color(0xFFFDFDFD),
          fontSize: 7,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.5,
          shadows: [Shadow(color: Color(0x66000000), blurRadius: 2)],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(cx - tp.width / 2, size.y - tp.height - 2));
  }
}

// ---------------------------------------------------------------------------
// Simple burst particle
// ---------------------------------------------------------------------------
class _BurstParticle extends Component {
  Vector2 _pos;
  final Vector2 _velocity;
  final Color _color;
  double _life = 0.5;

  _BurstParticle({
    required Vector2 position,
    required Vector2 velocity,
    required Color color,
  }) : _pos = position.clone(),
       _velocity = velocity,
       _color = color;

  @override
  void update(double dt) {
    _life -= dt;
    _pos += _velocity * dt;
    if (_life <= 0) removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    final alpha = (_life / 0.5).clamp(0.0, 1.0);
    canvas.drawCircle(
      Offset(_pos.x, _pos.y),
      5 * alpha,
      Paint()..color = _color.withValues(alpha: alpha),
    );
  }
}
