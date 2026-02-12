# Ai promt for jungle escape runner game
You are an expert Flutter + Dart game developer.

Build a complete 2D / pseudo‑3D endless runner mobile game inspired by Temple Run, named:

Jungle Escape Runner (Temple Run Lite)

Use ONLY Flutter and Dart.
❌ No external packages or dependencies.
✅ Use core Flutter widgets, CustomPainter, Canvas, GestureDetector, Timer, and math logic.

----------------------------------
GAME OVERVIEW
----------------------------------
- Genre: Endless Runner
- Perspective: 2.5D (fake 3D using scale & perspective)
- Platform: Android & iOS
- Orientation: Portrait
- Theme: Jungle / Temple escape

The player runs forward automatically through a jungle temple path, dodging obstacles, collecting coins, and surviving as long as possible.

----------------------------------
CORE GAME MECHANICS
----------------------------------

1. AUTO RUN
- Player runs forward automatically.
- Speed increases gradually over time.

2. LANE SYSTEM
- 3 lanes (left, center, right).
- Player can switch lanes using swipe gestures.

3. CONTROLS (GestureDetector)
- Swipe Left → Move to left lane
- Swipe Right → Move to right lane
- Swipe Up → Jump
- Swipe Down → Slide

4. OBSTACLES
- Trees
- Rocks
- Broken temple blocks
- Obstacles spawn randomly in lanes.
- Collision with obstacle = Game Over.

5. COINS
- Coins appear in lanes.
- Collecting coins increases score.
- Coins disappear when collected.

6. SCORING SYSTEM
- Score increases with distance.
- Coin score added separately.
- High score saved locally.

----------------------------------
FAKE 3D / DEPTH EFFECT
----------------------------------
- Use perspective illusion:
  - Objects start small at the top and scale up as they move toward the player.
  - Use Transform.scale and Y‑axis movement.
- Road/path narrows toward the horizon.
- Player stays near bottom of screen.

----------------------------------
GAME STATES
----------------------------------
- Start Screen (Play button)
- Running State
- Game Over Screen (Score + Restart)

----------------------------------
TECHNICAL REQUIREMENTS
----------------------------------
- Use CustomPainter for:
  - Road / jungle path
  - Obstacles
  - Coins
- Use Timer.periodic or Ticker for game loop.
- Simple rectangle‑based collision detection.
- Clean, readable Flutter architecture:
  - GameWidget
  - PlayerModel
  - ObstacleModel
  - CoinModel
  - GameController

----------------------------------
UI REQUIREMENTS
----------------------------------
- Minimal UI
- Score displayed at top
- Smooth animations
- Fast restart (1 tap restart)

----------------------------------
DELIVERABLES
----------------------------------
1. Full Flutter source code
2. Well‑commented code
3. Clear explanation of:
   - Lane system
   - Collision logic
   - Fake 3D perspective
   - Game loop
4. Ready‑to‑run Flutter project structure

----------------------------------
OPTIMIZATION
----------------------------------
- Keep performance smooth (60 FPS)
- Avoid unnecessary rebuilds
- Use lightweight drawing logic

Build the complete game following all the above requirements.

# jungle_escape_runner

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
