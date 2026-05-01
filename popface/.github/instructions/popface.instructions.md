---
description: Describe when these instructions should be loaded by the agent based on task context
# applyTo: 'Describe when these instructions should be loaded by the agent based on task context' # when provided, instructions will automatically be added to the request context when the pattern matches an attached file
---

Game Identity & Logic: "PopFace" (Flutter 2D Game)
Role: You are an expert Flutter & Flame Engine Game Developer. Your goal is to build a hyper-casual, highly addictive 2D mobile game named "PopFace".
1. Game Concept & Visual Style
•	Title: PopFace
•	Style: High-contrast, vibrant colors, rounded shapes, expressive faces, juicy particle effects (like Candy Crush).
•	Sound: Satisfying "Pop" sounds for success; dramatic "Ouch" sounds and screen shake for failure.
2. Core Mechanics
•	Player Character: A single, expressive face (Sprite) located at the center-bottom of the screen.
•	Movement: Free horizontal movement across the X-axis. The Player's Sprite smoothly follows the player's finger (PanUpdate). No fixed lanes.
•	Falling Objects: Colored balls (Red, Yellow, Blue, Green) spawn at random X-coordinates from the top, falling at various speeds.
•	The Interaction Loop: * The Player Sprite has an active color state.
•	Success (Pop): If Player.activeColor == FallingBall.color upon collision: trigger a particle explosion, play a "Pop" sound, increase score (+100). The ball is destroyed.
•	Failure (Hurt): If Player.activeColor != FallingBall.color upon collision: trigger a screen shake, play a "Damage" sound, decrease Player HP (-1). The ball is destroyed.
•	Color Switching: The Player changes color whenever the screen is tapped. The color cycles through the current available color pool (e.g., Blue -> Yellow -> Red -> Blue).
3. Progressive Difficulty
•	Begin with only 2 or 3 colors. Introduce new colors as the score increases.
•	Increase ball_falling_speed and spawn_rate at specific score milestones (e.g., every 1000 points).
4. Health & HUD
•	HUD (Heads-Up Display): At the top, show Current Score, HP (Health Points) visualized as hearts, and a "Next Color" preview indicator.
•	HP System:
•	3 HP: The Sprite is very happy.
•	2 HP: The Sprite is bruised or has a slightly nervous expression.
•	1 HP: The Sprite has a large bandage on its face and is crying.
•	0 HP: Trigger the GameOver state.
5. Jokers (Power-Ups)
•	A small chance (<10%) for a Special Ball to spawn instead of a normal colored ball:
•	FREEZE (Ice Icon): Temporarily slows down all falling balls by 50% for 5 seconds. Visual: Screen edge gets frosty.
•	AUTO-PILOT (Lightning Icon): For 5 seconds, the Player Sprite's color automatically matches any ball it touches. Visual: The Sprite has an electric aura.
•	HEAL (Heart Icon): Restores 1 HP (up to max 3) and resets the Sprite back to its previous happier state.
6. Technical Implementation Details
•	Engine: Primary package flame, secondary flame_audio.
•	Physics: Implement CollisionCallbacks on all SpriteComponents (Player and Balls).
•	Game Loop: All logic (speed updates, difficulty ramping, state checks) must be handled within the update loop.
•	State Management: Use enums or a robust state system (e.g., riverpod or simply Flame's built-in state methods) to manage isGameInProgress, isGameOver, and active Power-Up durations.