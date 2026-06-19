import 'package:flutter/material.dart';
import '../models/player.dart';
import '../models/level.dart';
import '../models/bullet.dart';
import '../models/enemy.dart';

class GamePainter extends CustomPainter {
  final Player player;
  final GameLevel level;
  final List<Bullet> bullets;
  final List<Enemy> enemies;

  GamePainter({
    required this.player,
    required this.level,
    required this.bullets,
    required this.enemies,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Configuración de Paletas Procedurales Retro
    final wallPaint = Paint()..color = Colors.grey[800]!;
    final brickLinePaint = Paint()..color = Colors.black45..strokeWidth = 2;
    final floorPaint = Paint()..color = const Color(0xff141414);
    final doorPaint = Paint()..color = Colors.brown[800]!;
    final acidPaint = Paint()..color = const Color(0xff22aa22);

    // --- RENDERIZADO DEL MAPA CON TEXTURAS DE PIXEL ART PROCEDURAL ---
    for (int row = 0; row < level.mapData.length; row++) {
      for (int col = 0; col < level.mapData[row].length; col++) {
        int tile = level.mapData[row][col];
        Rect rect = Rect.fromLTWH(
          col * level.tileSize,
          row * level.tileSize,
          level.tileSize,
          level.tileSize,
        );

        if (tile == GameLevel.WALL) {
          // Bloque Base
          canvas.drawRect(rect, wallPaint);
          // Efecto de Ladrillo Retro de Líneas Cruzadas
          canvas.drawLine(rect.topLeft, rect.topRight, brickLinePaint);
          canvas.drawLine(Offset(rect.left, rect.top + 16), Offset(rect.right, rect.top + 16), brickLinePaint);
          canvas.drawLine(Offset(rect.left + 16, rect.top), Offset(rect.left + 16, rect.top + 16), brickLinePaint);
          canvas.drawLine(Offset(rect.left + 8, rect.top + 16), Offset(rect.left + 8, rect.bottom), brickLinePaint);
        } else if (tile == GameLevel.DOOR) {
          canvas.drawRect(rect, doorPaint);
          // Rejillas de metal procedurales en puertas
          for (double i = 4; i < level.tileSize; i += 8) {
            canvas.drawLine(Offset(rect.left + i, rect.top), Offset(rect.left + i, rect.bottom), brickLinePaint);
          }
        } else if (tile == GameLevel.ACID) {
          canvas.drawRect(rect, acidPaint);
          // Burbujas radiactivas
          canvas.drawCircle(Offset(rect.left + 8, rect.top + 8), 2, Paint()..color = Colors.greenAccent);
          canvas.drawCircle(Offset(rect.left + 20, rect.top + 18), 3, Paint()..color = Colors.greenAccent);
        } else {
          canvas.drawRect(rect, floorPaint);
        }
      }
    }

    // --- RENDERIZADO DE ENTIDADES ---
    // Jugador (Estilizado como un Marine de operaciones especiales)
    final playerPaint = Paint()..color = Colors.green[800]!;
    canvas.drawCircle(Offset(player.x, player.y), player.radius, playerPaint);
    canvas.drawCircle(Offset(player.x, player.y), player.radius - 4, Paint()..color = Colors.lightGreen);

    // Dirección de la mira con sombreado de cañón
    canvas.drawLine(
      Offset(player.x, player.y),
      Offset(player.x + player.dirX * 22, player.y + player.dirY * 22),
      Paint()..color = Colors.red..strokeWidth = 3
    );

    // Enemigos con Rostros Procedurales Violentos (Estilo Ojo de Demonio)
    for (var enemy in enemies) {
      final isMelee = enemy.attackType == 'melee';
      final enemyPaint = Paint()..color = isMelee ? const Color(0xffb71c1c) : const Color(0xff4a148c);
      canvas.drawCircle(Offset(enemy.x, enemy.y), enemy.radius, enemyPaint);
      
      // Núcleo brillante / Ojo cibernético central
      canvas.drawCircle(
        Offset(enemy.x, enemy.y), 
        3, 
        Paint()..color = isMelee ? Colors.yellowAccent : Colors.cyanAccent
      );
    }

    // Balas de Plasma y Fuego con Estela de Brillo Traslúcido
    for (var bullet in bullets) {
      canvas.drawCircle(Offset(bullet.x, bullet.y), bullet.radius + 2, Paint()..color = bullet.color.withOpacity(0.4));
      canvas.drawCircle(Offset(bullet.x, bullet.y), bullet.radius, Paint()..color = Colors.white);
    }
  }

  @override
  bool shouldRepaint(covariant GamePainter oldDelegate) => true;
}