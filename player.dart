class Player {
  double x;
  double y;
  double radius; // Requisito para colisiones circulares procedurales
  double speed;
  
  // Dirección hacia donde mira/apunta el jugador (Vectores unitarios)
  double dirX;
  double dirY;

  // Estadísticas del HUD estilo DOOM
  int health;
  int armor;

  Player({
    required this.x,
    required this.y,
    this.radius = 15.0,
    this.speed = 150.0, // Subimos la velocidad porque se mide en píxeles por segundo con dt
    this.dirX = 1.0,    // Mirando a la derecha por defecto
    this.dirY = 0.0,
    this.health = 100,
    this.armor = 0,
  });

  // Método para actualizar la posición basado en el Delta Time (dt) del Ticker
  void move(double moveX, double moveY, double dt) {
    x += moveX * speed * dt;
    y += moveY * speed * dt;
  }
}