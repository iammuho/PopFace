import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:popface/game/game_hud.dart';
import 'package:popface/game/game_over_overlay.dart';
import 'package:popface/game/popface_game.dart';

class GameScreen extends StatelessWidget {
  final PopFaceGame game;

  const GameScreen({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          GameWidget(
            game: game,
            overlayBuilderMap: {
              GameOverOverlay.overlayKey: (_, g) =>
                  GameOverOverlay(game: g as PopFaceGame),
            },
          ),
          // HUD lives on top of the Flame canvas as a Flutter widget
          IgnorePointer(child: GameHud(game: game)),
        ],
      ),
    );
  }
}
