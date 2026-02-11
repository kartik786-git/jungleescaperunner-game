enum EntityType { tree, rock, templeBlock, coin }

class GameEntityModel {
  int lane; // 0, 1, 2
  double zDistance; // Distance from camera (0.0 is far horizon, 1.0 is player pos)
  EntityType type;
  bool isCollected; // For coins

  GameEntityModel({
    required this.lane,
    required this.zDistance,
    required this.type,
    this.isCollected = false,
  });
}
