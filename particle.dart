import 'dart:ui';

class GameParticle {
  double x, y;
  double vx, vy;
  double life; // De 1.0 a 0.0
  final Color color;

  GameParticle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.color,
    this.life = 1.0,
  });

  void update(double dt) {
    x += vx * dt;
    y += vy * dt;
    life -= dt * 2.0; // Desvanecimiento rápido
  }
}