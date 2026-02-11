import 'package:flutter/material.dart';
import '../controllers/game_controller.dart';
import '../painters/game_painter.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with SingleTickerProviderStateMixin {
  late GameController _controller;
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _controller = GameController();
    _animationController = AnimationController(vsync: this, duration: const Duration(milliseconds: 1000));
    _animationController.repeat(); // Just to drive the painter if needed
    
    // We can also use AnimatedBuilder to listen to controller
    _controller.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void _handleVerticalSwipe(DragEndDetails details) {
    if (details.primaryVelocity! < 0) {
      // Swipe Up
      _controller.jump();
    } else if (details.primaryVelocity! > 0) {
      // Swipe Down
      _controller.slide();
    }
  }

  void _handleHorizontalSwipe(DragEndDetails details) {
    if (details.primaryVelocity! < 0) {
      // Swipe Left
      _controller.moveLeft();
    } else if (details.primaryVelocity! > 0) {
      // Swipe Right
      _controller.moveRight();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
        onVerticalDragEnd: _handleVerticalSwipe,
        onHorizontalDragEnd: _handleHorizontalSwipe,
        child: Stack(
          children: [
            // Game Render
            SizedBox.expand(
              child: CustomPaint(
                painter: GamePainter(_controller, animation: _animationController),
              ),
            ),
            
            // UI Overlay
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Score
                    Text(
                      'Score: ${_controller.score}', 
                      style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)
                    ),
                    Text(
                      'Coins: ${_controller.coins}', 
                      style: const TextStyle(color: Colors.yellow, fontSize: 20, fontWeight: FontWeight.bold)
                    ),
                  ],
                ),
              ),
            ),
            
            // Start / Game Over Screens
            if (!_controller.isPlaying && !_controller.isGameOver)
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'JUNGLE RUNNER',
                      style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: Colors.greenAccent, shadows: [Shadow(blurRadius: 10, color: Colors.black)]),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () {
                        _controller.startGame();
                      },
                      style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15)),
                      child: const Text('START RUN', style: TextStyle(fontSize: 24)),
                    ),
                  ],
                ),
              ),
              
            if (_controller.isGameOver)
              Container(
                color: Colors.black54,
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'GAME OVER',
                        style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: Colors.red),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Final Score: ${_controller.score}',
                        style: const TextStyle(fontSize: 24, color: Colors.white),
                      ),
                       Text(
                        'Coins Collected: ${_controller.coins}',
                        style: const TextStyle(fontSize: 20, color: Colors.yellow),
                      ),
                      const SizedBox(height: 30),
                      ElevatedButton(
                        onPressed: () {
                          _controller.startGame();
                        },
                        style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15)),
                        child: const Text('TRY AGAIN', style: TextStyle(fontSize: 24)),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
