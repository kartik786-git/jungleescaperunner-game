import 'package:flutter/material.dart';
import '../models/player_model.dart';
import '../models/game_entity_model.dart';
import '../controllers/game_controller.dart';
// import 'dart:math';

class GamePainter extends CustomPainter {
  final GameController controller;
  final Animation<double> animation; // For smooth animations if needed

  GamePainter(this.controller, {required this.animation}) : super(repaint: controller);

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Draw Background (Sky/Jungle)
    _drawBackground(canvas, size);

    // 2. Draw Road with Perspective
    _drawRoad(canvas, size);

    // 3. Draw Entities (Sorted by Z to handle depth)
    // We need to sort: Farthest (low Z) first, Nearest (high Z) last.
    // However, our Z logic in Controller was: 0.0 = Horizon, 1.0 = Screen Bottom.
    // So we draw Z=0 first.
    
    // Create a list of all renderable objects including player
    // Actually, Player is always at a fixed Z (e.g. 0.8), but we might want to sort if entities get in front.
    // For simplicity, let's draw entities, then player on top (since player is usually "closest" or central).
    // Or better: Sort all.
    
    List<dynamic> renderQueue = [];
    renderQueue.addAll(controller.entities);
    renderQueue.add(controller.player); // Treat player as having a Z too.
    
    // Sort logic
    // Player Z is fixed, say 0.85
    
    renderQueue.sort((a, b) {
      double zA = (a is PlayerModel) ? 0.85 : (a as GameEntityModel).zDistance;
      double zB = (b is PlayerModel) ? 0.85 : (b as GameEntityModel).zDistance;
      return zA.compareTo(zB);
    });

    for (var object in renderQueue) {
      if (object is GameEntityModel) {
        _drawEntity(canvas, size, object);
      } else if (object is PlayerModel) {
        _drawPlayer(canvas, size, object);
      }
    }
    
    // 4. Draw Score/UI (optional here, but better in Widget)
  }

  void _drawBackground(Canvas canvas, Size size) {
    // Gradient Sky
    final paint = Paint()
      ..shader = LinearGradient(
        colors: [Colors.lightBlue.shade300, Colors.green.shade800],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        stops: const [0.3, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
      
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint);
    
    // Horizon Line
    final horizonY = size.height * 0.3; // Horizon at 30% from top
    // Draw some distant jungle trees/shapes
  }

  void _drawRoad(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.brown;
    final borderPaint = Paint()..color = Colors.brown.shade800..style = PaintingStyle.stroke..strokeWidth = 2;

    double horizonY = size.height * 0.3;
    double bottomY = size.height;
    double centerX = size.width / 2;

    // Road Widths
    double horizonWidth = size.width * 0.1; // Narrow at top
    double bottomWidth = size.width * 0.9;  // Wide at bottom

    Path roadPath = Path();
    roadPath.moveTo(centerX - horizonWidth / 2, horizonY);
    roadPath.lineTo(centerX + horizonWidth / 2, horizonY);
    roadPath.lineTo(centerX + bottomWidth / 2, bottomY);
    roadPath.lineTo(centerX - bottomWidth / 2, bottomY);
    roadPath.close();

    canvas.drawPath(roadPath, paint);
    canvas.drawPath(roadPath, borderPaint);

    // Draw Lane Lines
    // 3 Lanes -> 2 Dividers
    final linePaint = Paint()..color = Colors.white.withValues(alpha: 0.5)..strokeWidth = 1;
    
    for (int i = 1; i < 3; i++) {
      // Interpolate X based on lane division
      // Lane 0 | Lane 1 | Lane 2
      // Dividers at 33% and 66% of width
      
      double t = i / 3.0; // 0.33, 0.66
      
      // Top X (Horizon)
      double x1 = (centerX - horizonWidth / 2) + horizonWidth * t;
      // Bottom X
      double x2 = (centerX - bottomWidth / 2) + bottomWidth * t;
      
      canvas.drawLine(Offset(x1, horizonY), Offset(x2, bottomY), linePaint);
    }
  }

  void _drawEntity(Canvas canvas, Size size, GameEntityModel entity) {
    if (entity.isCollected) return; // Don't draw collected coins
    
    // Calculate Screen Position
    Offset pos = _calculateScreenPosition(size, entity.lane, entity.zDistance);
    double scale = _calculateScale(entity.zDistance);

    double horizonY = size.height * 0.3;
    // double drawY = pos.dy; // Unused
    
    // Don't draw if behind camera or too high up (clipping)
    if (entity.zDistance < 0 || entity.zDistance > 1.2) return;

    if (entity.type == EntityType.coin) {
      final paint = Paint()..color = Colors.yellow;
      double radius = 10 * scale;
      canvas.drawCircle(pos, radius, paint);
      
      // Shine effect
      final shine = Paint()..color = Colors.white.withValues(alpha: 0.8);
      canvas.drawCircle(pos - Offset(radius*0.3, radius*0.3), radius*0.3, shine);
      
    } else if (entity.type == EntityType.tree) {
      // Draw Tree (Trunk + Leaves)
      final trunkPaint = Paint()..color = Colors.brown[700]!;
      final leavesPaint = Paint()..color = Colors.green[800]!;
      
      double width = 40 * scale;
      double height = 80 * scale;
      
      Rect trunkRect = Rect.fromCenter(center: pos.translate(0, -height/4), width: width*0.3, height: height*0.5);
      canvas.drawRect(trunkRect, trunkPaint);
      
      // Leaves
      canvas.drawCircle(pos.translate(0, -height*0.6), width*0.8, leavesPaint);
      
    } else {
      // Rock
      final rockPaint = Paint()..color = Colors.grey;
      double sizeVal = 30 * scale;
      Rect rockRect = Rect.fromCenter(center: pos.translate(0, -sizeVal/2), width: sizeVal, height: sizeVal*0.8);
      canvas.drawOval(rockRect, rockPaint);
    }
  }

  void _drawPlayer(Canvas canvas, Size size, PlayerModel player) {
    // Player is fixed at Z=0.85 typically, but logic might vary lane x
    // Let's use logic consistent with entities
    
    double playerZ = 0.85;
    Offset pos = _calculateScreenPosition(size, player.lane, playerZ);
    double scale = _calculateScale(playerZ);
    
    // Apply visual effects for Jumping/Sliding
    double jumpOffset = 0;
    if (player.state == PlayerState.jumping) {
      jumpOffset = player.jumpHeight * size.height * 2; // Scale jump visually
    }
    
    double slideFactor = (player.state == PlayerState.sliding) ? 0.5 : 1.0;
    
    final paint = Paint()..color = Colors.orange; // Player Color
    
    double width = 40 * scale;
    double height = 60 * scale * slideFactor;
    
    // Draw Shadow
    // Correct Dart: Colors.black.withValues(alpha: 0.3)
    final shadowPaint2 = Paint()..color = Colors.black.withValues(alpha: 0.3);
    canvas.drawOval(Rect.fromCenter(center: pos, width: width, height: width*0.3), shadowPaint2);
    
    // Draw Body
    // Position is ground point. Body goes UP from there.
    Rect bodyRect = Rect.fromCenter(
      center: pos.translate(0, -height / 2 - jumpOffset), 
      width: width, 
      height: height
    );
    
    canvas.drawRRect(RRect.fromRectAndRadius(bodyRect, Radius.circular(8)), paint);
    
    // Head (if not sliding too flat?)
    if (player.state != PlayerState.sliding) {
      canvas.drawCircle(pos.translate(0, -height - jumpOffset - 10*scale), 12*scale, Paint()..color = Colors.orange.shade200);
    }
  }

  // --- Helper Methods ---
  
  // Maps Logic Coord (Lane, Z) to Screen Coord (X, Y)
  Offset _calculateScreenPosition(Size size, int lane, double z) {
    double horizonY = size.height * 0.3;
    double bottomY = size.height;
    double totalHeight = bottomY - horizonY;
    
    // Y Position based on Z (0.0 to 1.0)
    // Non-linear projection looks better for depth (Perspective)
    // Standard perspective: y = f / (z_depth)
    // But here Z is 0..1 where 0 is far.
    // Let's map Z linearly to Y for simplicity for now, or power curve
    
    double y = horizonY + (totalHeight * z);
    
    // X Position
    double centerX = size.width / 2;
    double horizonWidth = size.width * 0.1;
    double bottomWidth = size.width * 0.9;
    
    // Interpolate width at current Z
    double currentRoadWidth = horizonWidth + (bottomWidth - horizonWidth) * z;
    double laneWidth = currentRoadWidth / 3;
    
    // Lane 0: Left (-1), Lane 1: Center (0), Lane 2: Right (+1)
    double laneOffsetIndex = (lane - 1).toDouble(); // -1, 0, 1
    
    // We add some subtle interaction value if switching lanes (animated in controller?) 
    // For now, snap to lane.
    
    double x = centerX + (laneOffsetIndex * laneWidth);
    
    return Offset(x, y);
  }

  double _calculateScale(double z) {
    // Things get smaller as Z approaches 0
    // Linear scale: 0.2 at horizon, 1.0 at bottom
    return 0.2 + (0.8 * z);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
