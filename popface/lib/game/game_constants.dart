import 'package:flutter/material.dart';

// ---------------------------------------------------------------------------
// Ball colours available in the game
// ---------------------------------------------------------------------------
enum BallColor { red, yellow, blue, green }

extension BallColorExt on BallColor {
  Color get color {
    switch (this) {
      case BallColor.red:
        return const Color(0xFFEF5350);
      case BallColor.yellow:
        return const Color(0xFFFDD835);
      case BallColor.blue:
        return const Color(0xFF1E88E5);
      case BallColor.green:
        return const Color(0xFF43A047);
    }
  }

  String get label {
    switch (this) {
      case BallColor.red:
        return 'Red';
      case BallColor.yellow:
        return 'Yellow';
      case BallColor.blue:
        return 'Blue';
      case BallColor.green:
        return 'Green';
    }
  }
}

// ---------------------------------------------------------------------------
// Power-up type
// ---------------------------------------------------------------------------
enum PowerUpType { autoPilot, heal, rainbow, shield, vortex }

extension PowerUpTypeExt on PowerUpType {
  /// Accent colour used for the HUD duration bar and ball icon tint.
  Color get accentColor {
    switch (this) {
      case PowerUpType.autoPilot:
        return const Color(0xFFFFEE58);
      case PowerUpType.heal:
        return const Color(0xFFEF9A9A);
      case PowerUpType.rainbow:
        return const Color(0xFFCE93D8); // purple
      case PowerUpType.shield:
        return const Color(0xFF80DEEA); // cyan
      case PowerUpType.vortex:
        return const Color(0xFFA5D6A7); // green
    }
  }

  /// Duration in seconds (null = instant, e.g. heal).
  double? get duration {
    switch (this) {
      case PowerUpType.autoPilot:
        return kAutoPilotDuration;
      case PowerUpType.rainbow:
        return kRainbowDuration;
      case PowerUpType.shield:
        return null; // lasts until used
      case PowerUpType.vortex:
        return kVortexDuration;
      case PowerUpType.heal:
        return null; // instant
    }
  }
}

// ---------------------------------------------------------------------------
// Difficulty milestones
// ---------------------------------------------------------------------------
class DifficultyLevel {
  final int minScore;
  final double ballSpeed; // pixels per second
  final double spawnInterval; // seconds between spawns
  final List<BallColor> colors;

  const DifficultyLevel({
    required this.minScore,
    required this.ballSpeed,
    required this.spawnInterval,
    required this.colors,
  });
}

const kDifficultyLevels = [
  DifficultyLevel(
    minScore: 0,
    ballSpeed: 220,
    spawnInterval: 2.0,
    colors: [BallColor.red, BallColor.blue],
  ),
  DifficultyLevel(
    minScore: 500,
    ballSpeed: 260,
    spawnInterval: 1.7,
    colors: [BallColor.red, BallColor.blue, BallColor.yellow],
  ),
  DifficultyLevel(
    minScore: 1500,
    ballSpeed: 310,
    spawnInterval: 1.4,
    colors: [BallColor.red, BallColor.blue, BallColor.yellow, BallColor.green],
  ),
  DifficultyLevel(
    minScore: 3000,
    ballSpeed: 370,
    spawnInterval: 1.1,
    colors: [BallColor.red, BallColor.blue, BallColor.yellow, BallColor.green],
  ),
  DifficultyLevel(
    minScore: 6000,
    ballSpeed: 440,
    spawnInterval: 0.85,
    colors: [BallColor.red, BallColor.blue, BallColor.yellow, BallColor.green],
  ),
];

// ---------------------------------------------------------------------------
// Misc
// ---------------------------------------------------------------------------
const kMaxHp = 3;
const kScorePerPop = 100;
const kBallRadius = 28.0;
const kPlayerRadius = 42.0;
const kPowerUpChance = 0.10; // 10%
const kAutoPilotDuration = 5.0;
const kRainbowDuration = 5.0;
const kVortexDuration = 6.0;
