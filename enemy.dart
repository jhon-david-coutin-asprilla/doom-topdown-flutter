class Enemy {
  double x;
  double y;
  double radius;
  double speed;
  int health;
  
  // Tipo de comportamiento: 'melee' (cuerpo a cuerpo) o 'ranged' (distancia)
  final String attackType; 
  
  // Temporizador interno para controlar cada cuánto tiempo ataca
  double attackCooldown = 0.0;

  Enemy({
    required this.x,
    required this.y,
    this.radius = 12.0,
    this.speed = 80.0, // Un poco más lento que el jugador para poder esquivarlo
    this.health = 40,   // Muere de unos 2 o 3 disparos de pistola
    required this.attackType,
  });
}