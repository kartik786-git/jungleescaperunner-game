import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../models/player_model.dart';
import '../models/game_entity_model.dart';

class GameController extends ChangeNotifier {
  // Game Configuration
  static const double gravity = 0.05;
  static const double jumpForce = 0.08;
  static const double initialSpeed = 0.01;
  static const double maxSpeed = 0.05;
  static const double speedIncrement = 0.00001;
  
  // Game State
  bool isPlaying = false;
  bool isGameOver = false;
  int score = 0;
  int coins = 0;
  double currentSpeed = initialSpeed;
  double distanceTraveled = 0;

  // Entities
  late PlayerModel player;
  List<GameEntityModel> entities = [];
  
  // Internal
  Timer? _gameLoopTimer;
  double _verticalVelocity = 0;
  Random _random = Random();

  GameController() {
    player = PlayerModel();
  }

  void startGame() {
    resetGame();
    isPlaying = true;
    isGameOver = false;
    notifyListeners();
    
    // 60 FPS Game Loop
    _gameLoopTimer = Timer.periodic(const Duration(milliseconds: 16), (timer) {
      update();
    });
  }

  void resetGame() {
    player.reset();
    entities.clear();
    score = 0;
    coins = 0;
    currentSpeed = initialSpeed;
    distanceTraveled = 0;
    _verticalVelocity = 0;
    isPlaying = false;
    isGameOver = false;
    _gameLoopTimer?.cancel();
    notifyListeners();
  }

  void update() {
    if (!isPlaying || isGameOver) return;

    distanceTraveled += currentSpeed;
    score = distanceTraveled.toInt();
    
    // Increase speed gradually
    if (currentSpeed < maxSpeed) {
      currentSpeed += speedIncrement;
    }

    _updatePlayerPhysics();
    _updateEntities();
    _spawnManager();
    _checkCollisions();

    notifyListeners();
  }

  void _updatePlayerPhysics() {
    // Jump logic
    if (player.state == PlayerState.jumping) {
      player.jumpHeight += _verticalVelocity;
      _verticalVelocity -= gravity;

      if (player.jumpHeight <= 0) {
        player.jumpHeight = 0;
        player.state = PlayerState.running;
        _verticalVelocity = 0;
      }
    }
    
    // Slide logic is handled by timer in input handler or simple state decay
  }

  void _updateEntities() {
    for (int i = entities.length - 1; i >= 0; i--) {
      var entity = entities[i];
      entity.zDistance += currentSpeed;

      // Remove if passed camera
      if (entity.zDistance > 1.2) {
        entities.removeAt(i);
      }
    }
  }

  void _spawnManager() {
    // Spawn checks based on distance or random chance
    // Just a simple random spawner for now
    if (_random.nextDouble() < 0.02) { // 2% chance per frame
      _spawnEntity();
    }
  }

  void _spawnEntity() {
    // Don't spawn too close to existing ones
    // (This is a naive check, can be improved)
    
    int lane = _random.nextInt(3);
    EntityType type = EntityType.values[_random.nextInt(EntityType.values.length)];
    
    // Adjust probabilities
    if (_random.nextDouble() > 0.7) {
      type = EntityType.coin;
    } else {
      // Obstacles
      type = _random.nextBool() ? EntityType.tree : EntityType.rock; // Simplified
    }

    entities.add(GameEntityModel(
      lane: lane,
      zDistance: -1.0, // Start far away (horizon is roughly 0.0 in painter, but let's say input is -1 to 1 or 0 to 1) 
                       // Wait, Painter logic: 0.0 is horizon, 1.0 is screen bottom.
                       // So Start at 0.0.
                       // Let's refine logical Z: 0.0 = Horizon, 1.0 = Player.
                       // So new entities spawn at 0.0.
      type: type,
    ));
    
    // Fix Z logic:
    // If we want them to appear from horizon, zDistance should start at 0.0 and go to 1.0.
    entities.last.zDistance = 0.01; 
  }

  void _checkCollisions() {
    // Simple collision: checks if entity is in same lane and close enough in Z
    // Player is at Z ~ 0.8 - 0.9 (near bottom)
    
    double playerZ = 0.9;
    double collisionThreshold = 0.1; // Tolerance

    for (var entity in entities) {
      if (entity.isCollected) continue;

      bool zCollision = (entity.zDistance - playerZ).abs() < collisionThreshold;
      
      if (zCollision && entity.lane == player.lane) {
        if (entity.type == EntityType.coin) {
          // Collect Coin
          entity.isCollected = true;
          coins += 1;
        } else {
          // Obstacle
          // Check for Jump/Slide vs Obstacle Type
          // Tree -> Needs Slide (or Jump if low?) - Let's keep it simple: TREE = HIT
          // Rock -> Needs Jump
          // For now, any obstacle = Game Over unless mechanics are specific
          
          bool avoided = false;
          // Example: if type is Rock and player is jumping, avoid.
          // if type is Tree (high) and player is sliding, avoid.
          
          if (!avoided) {
            gameOver();
          }
        }
      }
    }
  }

  void gameOver() {
    isGameOver = true;
    isPlaying = false;
    _gameLoopTimer?.cancel();
    notifyListeners();
  }

  // Input Handlers
  void moveLeft() {
    if (player.lane > 0) player.lane--;
    notifyListeners();
  }

  void moveRight() {
    if (player.lane < 2) player.lane++;
    notifyListeners();
  }

  void jump() {
    if (player.state == PlayerState.running) {
      player.state = PlayerState.jumping;
      _verticalVelocity = jumpForce;
      notifyListeners();
    }
  }

  void slide() {
    if (player.state == PlayerState.running) {
      player.state = PlayerState.sliding;
      // Timer to reset slide
      Timer(const Duration(milliseconds: 800), () {
        if (player.state == PlayerState.sliding) {
          player.state = PlayerState.running;
          notifyListeners();
        }
      });
    }
  }

  @override
  void dispose() {
    _gameLoopTimer?.cancel();
    super.dispose();
  }
}
