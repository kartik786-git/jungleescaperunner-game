enum PlayerState { running, jumping, sliding, dead }

class PlayerModel {
  int lane; // 0: Left, 1: Center, 2: Right
  PlayerState state;
  double jumpHeight; // Vertical offset for jumping
  double slideHeight; // Height reduction for sliding

  PlayerModel({
    this.lane = 1,
    this.state = PlayerState.running,
    this.jumpHeight = 0.0,
    this.slideHeight = 1.0, // Normal height scale
  });

  void reset() {
    lane = 1;
    state = PlayerState.running;
    jumpHeight = 0.0;
    slideHeight = 1.0;
  }
}
