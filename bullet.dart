import 'package:flutter/material.dart';

class Bullet {
  double x;
  double y;
  final double dx; // Dirección en X (Vector unitario)
  final double dy; // Dirección en Y (Vector unitario)
  final double speed;
  final double radius;
  final Color color;

  Bullet({
    required this.x,
    required this.y,
    required this.dx,
    required this.dy,
    this.speed = 350.0,
    this.radius = 3.0,
    this.color = Colors.yellow, // Color por defecto (Pistola)
  });

  // Mueve la bala hacia adelante en base al Delta Time
  void update(double dt) {
    x += dx * speed * dt;
    y += dy * speed * dt;
  }
}