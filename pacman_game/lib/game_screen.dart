import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'constants.dart';
import 'game_map.dart';
import 'game_painter.dart';
import 'score_display.dart';
import 'win_dialog.dart';
import 'ghost.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  double pacmanX = 1.0;
  double pacmanY = 1.0;
  int score = 0;
  String direction = 'right';
  String? nextDirection; // Nueva dirección pendiente
  late Timer gameTimer;
  bool gameRunning = true;
  bool gameStarted = false; // Controla si el juego ha comenzado
  late List<Ghost> ghosts;

  @override
  void initState() {
    super.initState();
    GameMap.resetMap();
    initializeGhosts();
    startGame();
  }

  void initializeGhosts() {
    ghosts = [
      Ghost(x: 7.0, y: 3.0, id: 1),
      Ghost(x: 6.0, y: 4.0, id: 2),
      Ghost(x: 8.0, y: 4.0, id: 3),
    ];
  }

  void startGame() {
    gameTimer = Timer.periodic(const Duration(milliseconds: 200), (timer) {
      if (gameRunning && gameStarted) {
        movePacman();
        moveGhosts();
        checkGhostCollisions();
      }
    });
  }

  @override
  void dispose() {
    gameTimer.cancel();
    super.dispose();
  }

  void resetGame() {
    setState(() {
      pacmanX = 1.0;
      pacmanY = 1.0;
      score = 0;
      direction = 'right';
      nextDirection = null;
      gameRunning = true;
      gameStarted = false;
      GameMap.resetMap();
      initializeGhosts();
    });
  }

  void checkGhostCollisions() {
    for (Ghost ghost in ghosts) {
      if (ghost.collidedWith(pacmanX, pacmanY)) {
        // Perder puntos al chocar con un fantasma
        setState(() {
          score += kGhostCollisionPoints; // -100 puntos
          // Reiniciar posición de Pac-Man
          pacmanX = 1.0;
          pacmanY = 1.0;
          direction = 'right';
          nextDirection = null;
        });

        // Reiniciar posiciones de los fantasmas
        ghosts[0].reset(7.0, 3.0);
        ghosts[1].reset(6.0, 4.0);
        ghosts[2].reset(8.0, 4.0);

        // Si los puntos son muy negativos, game over
        if (score <= -500) {
          gameRunning = false;
          showGameOverDialog();
        }
        break; // Solo procesar una colisión por ciclo
      }
    }
  }

  void showGameOverDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.black87,
          title: const Text('¡Game Over!', style: TextStyle(color: Colors.red)),
          content: Text(
            'Tu puntuación: $score\n\nPerdiste demasiadas vidas.',
            style: const TextStyle(color: Colors.white),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                resetGame();
              },
              child: const Text(
                'Jugar de nuevo',
                style: TextStyle(color: Colors.blue),
              ),
            ),
          ],
        );
      },
    );
  }

  void moveGhosts() {
    for (Ghost ghost in ghosts) {
      ghost.move();
    }
  }

  void movePacman() {
    setState(() {
      // Si hay una dirección pendiente válida, cambiar a ella
      if (nextDirection != null && isValidDirectionChange(nextDirection!)) {
        direction = nextDirection!;
        nextDirection = null;
      }

      double newX = pacmanX;
      double newY = pacmanY;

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

      if (!GameMap.isWall(gridX, gridY)) {
        pacmanX = newX;
        pacmanY = newY;

        final cell = GameMap.layout[gridY][gridX];
        if (cell == 2) {
          GameMap.layout[gridY][gridX] = 0;
          score += kNormalDotPoints;
        } else if (cell == 3) {
          GameMap.layout[gridY][gridX] = 0;
          score += kPowerDotPoints;
        }

        // Verificar si se comieron todos los puntos
        bool allDotsEaten = true;
        for (int y = 0; y < kMapHeight; y++) {
          for (int x = 0; x < kMapWidth; x++) {
            if (GameMap.layout[y][x] == 2 || GameMap.layout[y][x] == 3) {
              allDotsEaten = false;
              break;
            }
          }
          if (!allDotsEaten) break;
        }

        if (allDotsEaten) {
          gameRunning = false;
          showWinDialog(context, score, resetGame);
        }
      }
    });
  }

  // Permitir cambio de dirección en cualquier momento (incluyendo retroceso)
  bool isValidDirectionChange(String newDirection) {
    return true;
  }

  void changeDirection(String newDirection) {
    setState(() {
      // Si el juego no ha comenzado, iniciarlo con la primera entrada
      if (!gameStarted) {
        gameStarted = true;
      }

      // Guardar la dirección pendiente si no es válida cambiar inmediatamente
      if (isValidDirectionChange(newDirection)) {
        direction = newDirection;
        nextDirection = null;
      } else {
        nextDirection = null;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return RawKeyboardListener(
      autofocus: true,
      focusNode: FocusNode()..requestFocus(),
      onKey: (RawKeyEvent event) {
        if (event is RawKeyDownEvent && gameRunning) {
          if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
            changeDirection('right');
          } else if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
            changeDirection('left');
          } else if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
            changeDirection('up');
          } else if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
            changeDirection('down');
          }
        }
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Column(
          children: [
            ScoreDisplay(score: score, onReset: resetGame),
            Expanded(
              child: Center(
                child: Container(
                  width: 450,
                  height: 300,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.blue, width: 3),
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: CustomPaint(
                    painter: GamePainter(
                      pacmanX: pacmanX,
                      pacmanY: pacmanY,
                      direction: direction,
                      ghosts: ghosts,
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Text(
                    isMobile
                        ? 'Usa los botones para mover a Pac-Man'
                        : 'Usa las flechas del teclado para mover a Pac-Man',
                    style: const TextStyle(color: Colors.white70, fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    !gameStarted
                        ? '⏹️ Presiona una flecha o botón para comenzar'
                        : gameRunning
                        ? '🎮 Jugando...'
                        : '⏸️ Juego pausado',
                    style: TextStyle(
                      color: !gameStarted
                          ? Colors.orange
                          : gameRunning
                          ? Colors.green
                          : Colors.red,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            // D-Pad controls para móvil
            if (isMobile)
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    // Botón arriba
                    SizedBox(
                      width: 80,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: gameRunning
                            ? () => changeDirection('up')
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(10),
                            ),
                          ),
                        ),
                        child: const Icon(
                          Icons.arrow_upward,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    // Botones izquierda, center, derecha
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 50,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: gameRunning
                                ? () => changeDirection('left')
                                : null,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue,
                              shape: const RoundedRectangleBorder(
                                borderRadius: BorderRadius.horizontal(
                                  left: Radius.circular(10),
                                ),
                              ),
                            ),
                            child: const Icon(
                              Icons.arrow_back,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: 30),
                        SizedBox(
                          width: 50,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: gameRunning
                                ? () => changeDirection('right')
                                : null,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue,
                              shape: const RoundedRectangleBorder(
                                borderRadius: BorderRadius.horizontal(
                                  right: Radius.circular(10),
                                ),
                              ),
                            ),
                            child: const Icon(
                              Icons.arrow_forward,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                    // Botón abajo
                    SizedBox(
                      width: 80,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: gameRunning
                            ? () => changeDirection('down')
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.vertical(
                              bottom: Radius.circular(10),
                            ),
                          ),
                        ),
                        child: const Icon(
                          Icons.arrow_downward,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
