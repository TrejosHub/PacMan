import 'dart:math';
import 'game_map.dart';

class Ghost {
  double x;
  double y;
  final int id;
  late String direction;
  final Random _random = Random();

  Ghost({required this.x, required this.y, required this.id}) {
    direction = _getRandomDirection();
  }

  String _getRandomDirection() {
    final directions = ['up', 'down', 'left', 'right'];
    return directions[_random.nextInt(directions.length)];
  }

  void move() {
    double newX = x;
    double newY = y;

    switch (direction) {
      case 'right':
        newX += 0.5;
        break;
      case 'left':
        newX -= 0.5;
        break;
      case 'up':
        newY -= 0.5;
        break;
      case 'down':
        newY += 0.5;
        break;
    }

    int gridX = newX.round();
    int gridY = newY.round();

    // Si choca con una pared o está fuera del mapa, cambia de dirección
    if (GameMap.isWall(gridX, gridY) || _random.nextDouble() < 0.2) {
      direction = _getRandomDirection();
      // Reintentar el movimiento con la nueva dirección
      move();
    } else {
      x = newX;
      y = newY;
    }
  }

  bool collidedWith(double pacmanX, double pacmanY) {
    return (x - pacmanX).abs() < 0.5 && (y - pacmanY).abs() < 0.5;
  }

  void reset(double initialX, double initialY) {
    x = initialX;
    y = initialY;
    direction = _getRandomDirection();
  }
}
