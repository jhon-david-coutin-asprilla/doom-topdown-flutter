import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'game/models/player.dart';
import 'game/models/level.dart';
import 'game/models/bullet.dart';
import 'game/models/enemy.dart';
import 'game/models/particle.dart';
import 'game/render/game_painter.dart';
import 'game/engine/game_engine.dart';

void main() => runApp(const MaterialApp(home: GameScreen(), debugShowCheckedModeBanner: false));

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});
  @override
  _GameScreenState createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  String _gameState = 'menu'; // Estados: 'menu', 'playing', 'gameover'
  
  late GameEngine _engine;
  late Player _player;
  late GameLevel _level;
  final List<Bullet> _bullets = [];
  final List<Enemy> _enemies = [];
  final List<GameParticle> _particles = [];

  double _moveX = 0.0, _moveY = 0.0;
  String _currentWeapon = 'pistol';
  
  int _playerHealth = 100;
  int _score = 0;
  bool _isDamagedFlash = false; // Controla el flash rojo en pantalla

  @override
  void initState() {
    super.initState();
    _initGameObjects();
  }

  void _initGameObjects() {
    _level = GameLevel();
    _player = Player(x: 50.0, y: 50.0);
    _playerHealth = 100;
    _bullets.clear();
    _enemies.clear();
    _particles.clear();

    // Spawn de oleada inicial
    _enemies.add(Enemy(x: 200.0, y: 100.0, attackType: 'melee'));
    _enemies.add(Enemy(x: 450.0, y: 140.0, attackType: 'ranged'));

    _engine = GameEngine();
    _engine.onUpdate = (dt) => _updateGame(dt);
    _engine.onRender = () {};
  }

  void _startGame() {
    setState(() {
      _initGameObjects();
      _gameState = 'playing';
      _engine.start();
    });
  }

  void _triggerExplosion(double x, double y, Color color) {
    final random = math.Random();
    for (int i = 0; i < 12; i++) {
      double angle = random.nextDouble() * math.pi * 2;
      double speed = random.nextDouble() * 120 + 40;
      _particles.add(GameParticle(
        x: x, y: y,
        vx: math.cos(angle) * speed,
        vy: math.sin(angle) * speed,
        color: color,
      ));
    }
  }

  void _triggerDamageFlash() {
    setState(() => _isDamagedFlash = true);
    Future.delayed(const Duration(milliseconds: 120), () {
      if (mounted) setState(() => _isDamagedFlash = false);
    });
  }

  void _updateGame(double dt) {
    if (_gameState != 'playing') return;

    setState(() {
      // 1. Movimiento Jugador + Colisiones X/Y
      double nextX = _player.x + _moveX * _player.speed * dt;
      int colTentativa = (nextX / _level.tileSize).floor();
      int rowActual = (_player.y / _level.tileSize).floor();
      if (_level.mapData[rowActual][colTentativa] != GameLevel.WALL) _player.x = nextX;

      double nextY = _player.y + _moveY * _player.speed * dt;
      int colActual = (_player.x / _level.tileSize).floor();
      int rowTentativa = (nextY / _level.tileSize).floor();
      if (_level.mapData[rowTentativa][colActual] != GameLevel.WALL) _player.y = nextY;

      // Daño ambiental por ácido
      if (_level.mapData[rowActual][colActual] == GameLevel.ACID && math.Random().nextDouble() < 0.05) {
        _playerHealth -= 2;
        _triggerDamageFlash();
      }

      // 2. Actualizar Balas
      for (var bullet in _bullets) {
        bullet.update(dt);
      }
      _bullets.removeWhere((b) => b.x < 0 || b.x > 800 || b.y < 0 || b.y > 400);

      // 3. Actualizar Partículas
      for (var p in _particles) {
        p.update(dt);
      }
      _particles.removeWhere((p) => p.life <= 0);

      // 4. Inteligencia Artificial de los Enemigos e Impacto Cuerpo a Cuerpo
      for (var enemy in _enemies) {
        double diffX = _player.x - enemy.x;
        double diffY = _player.y - enemy.y;
        double distance = math.sqrt(diffX * diffX + diffY * diffY);

        if (distance > 0) {
          double dirX = diffX / distance;
          double dirY = diffY / distance;
          
          if (distance > 15) {
            enemy.x += dirX * enemy.speed * dt;
            enemy.y += dirY * enemy.speed * dt;
          } else {
            // Mordisco cuerpo a cuerpo con retroceso/flash
            if (math.Random().nextDouble() < 0.03) {
              _playerHealth -= 10;
              _triggerDamageFlash();
            }
          }
        }
      }

      // 5. Colisiones Balas vs Enemigos con Spawn de Partículas Gore
      List<Bullet> bToRemove = [];
      List<Enemy> eToRemove = [];

      for (var b in _bullets) {
        for (var e in _enemies) {
          double dX = b.x - e.x;
          double dY = b.y - e.y;
          if (math.sqrt(dX * dX + dY * dY) < (b.radius + e.radius)) {
            bToRemove.add(b);
            e.health -= 35;
            if (e.health <= 0) {
              eToRemove.add(e);
              _score += 100;
              _triggerExplosion(e.x, e.y, Colors.red[900]!);
            }
          }
        }
      }
      _bullets.removeWhere((b) => bToRemove.contains(b));
      _enemies.removeWhere((e) => eToRemove.contains(e));

      // Verificar si limpió el nivel para saltar al siguiente
      if (_enemies.isEmpty) {
        if (_level.currentLevelIndex < 2) {
          _level.nextLevel();
          _player.x = 50; _player.y = 50;
          _enemies.add(Enemy(x: 300, y: 150, attackType: 'melee'));
          _enemies.add(Enemy(x: 500, y: 200, attackType: 'ranged'));
        }
      }

      // 6. Condición de Derrota Total
      if (_playerHealth <= 0) {
        _playerHealth = 0;
        _gameState = 'gameover';
        _engine.stop();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_gameState == 'menu') return _buildMenu();
    if (_gameState == 'gameover') return _buildGameOver();

    // Pantalla de Juego en curso + HUD + Efecto Daño
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Column(
            children: [
              // Canvas de Juego Principal (Foco del Teclado Integrado)
              Expanded(
                child: KeyboardListener(
                  focusNode: FocusNode()..requestFocus(),
                  onKeyEvent: (event) {
                    final isDown = event.runtimeType.toString() == 'KeyDownEvent' || event.runtimeType.toString() == 'KeyRepeatEvent';
                    final keyLabel = event.logicalKey.keyLabel.toLowerCase();

                    if (keyLabel == 'w' || keyLabel == 'arrow up') _moveY = isDown ? -1.0 : 0.0;
                    if (keyLabel == 's' || keyLabel == 'arrow down') _moveY = isDown ? 1.0 : 0.0;
                    if (keyLabel == 'a' || keyLabel == 'arrow left') _moveX = isDown ? -1.0 : 0.0;
                    if (keyLabel == 'd' || keyLabel == 'arrow right') _moveX = isDown ? 1.0 : 0.0;

                    if (_moveX != 0 || _moveY != 0) { _player.dirX = _moveX; _player.dirY = _moveY; }

                    if (event.runtimeType.toString() == 'KeyDownEvent') {
                      if (keyLabel == '1') setState(() => _currentWeapon = 'pistol');
                      if (keyLabel == '2') setState(() => _currentWeapon = 'shotgun');
                      if (keyLabel == '3') setState(() => _currentWeapon = 'plasma');

                      if (keyLabel == ' ' || keyLabel == 'space') {
                        if (_currentWeapon == 'pistol') {
                          _bullets.add(Bullet(x: _player.x, y: _player.y, dx: _player.dirX, dy: _player.dirY, speed: 450, color: Colors.yellow));
                        } else if (_currentWeapon == 'shotgun') {
                          _bullets.add(Bullet(x: _player.x, y: _player.y, dx: _player.dirX, dy: _player.dirY, speed: 380, color: Colors.orange));
                          _bullets.add(Bullet(x: _player.x, y: _player.y, dx: _player.dirX * 0.96 - _player.dirY * 0.25, dy: _player.dirX * 0.25 + _player.dirY * 0.96, speed: 380, color: Colors.orange));
                          _bullets.add(Bullet(x: _player.x, y: _player.y, dx: _player.dirX * 0.96 + _player.dirY * 0.25, dy: -_player.dirX * 0.25 + _player.dirY * 0.96, speed: 380, color: Colors.orange));
                        } else if (_currentWeapon == 'plasma') {
                          _bullets.add(Bullet(x: _player.x, y: _player.y, dx: _player.dirX, dy: _player.dirY, speed: 700, radius: 4, color: Colors.cyanAccent));
                        }
                      }
                    }
                  },
                  child: Container(
                    width: double.infinity,
                    height: double.infinity,
                    color: Colors.black,
                    child: CustomPaint(
                      painter: GamePainter(player: _player, level: _level, bullets: _bullets, enemies: _enemies),
                      // Pintamos las partículas dinámicamente encima usando un Painter anidado ultra rápido
                      foregroundPainter: _ParticlePainter(particles: _particles),
                    ),
                  ),
                ),
              ),
              
              // --- HUD METÁLICO ESTILO DOOM (CORREGIDO) ---
              Container(
                height: 70,
                // Movemos el color y el border dentro de BoxDecoration
                decoration: const BoxDecoration(
                  color: Color(0xff1e1e24),
                  border: Border(
                    top: BorderSide(color: Colors.grey, width: 3),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildHUDStat("VIDA", "$_playerHealth%", Colors.redAccent),
                    _buildHUDStat("SCORE", "$_score", Colors.amber),
                    _buildHUDStat("NIVEL", "${_level.currentLevelIndex + 1}", Colors.blueAccent),
                    _buildHUDStat("WEAPON", _currentWeapon.toUpperCase(), Colors.greenAccent),
                  ],
                ),
              )
            ],
          ),
          
          // --- CAPA DE DAÑO AMBIENTAL (FLASH ROJO) ---
          if (_isDamagedFlash)
            IgnorePointer(
              child: Container(color: Colors.red.withOpacity(0.35)),
            )
        ],
      ),
    );
  }

  Widget _buildHUDStat(String label, String value, Color color) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.bold, fontFamily: 'Courier')),
        const SizedBox(height: 4),
        // CAMBIADO: FontWeight.black -> FontWeight.w900
        Text(value, style: TextStyle(color: color, fontSize: 22, fontWeight: FontWeight.w900, fontFamily: 'Courier', letterSpacing: 2)),
      ],
    );
  }

  Widget _buildMenu() {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text("DOOM 2D", style: TextStyle(color: Colors.red, fontSize: 56, fontWeight: FontWeight.w900, letterSpacing: 4)),
            const Text("PROCEDURAL RETRO ENGINE", style: TextStyle(color: Colors.grey, fontSize: 14, letterSpacing: 2)),
            const SizedBox(height: 50),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red[900], padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15)),
              onPressed: _startGame,
              child: const Text("INGRESAR AL INFIERNO (START)", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGameOver() {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text("HAS MUERTO", style: TextStyle(color: Color(0xffb71c1c), fontSize: 48, fontWeight: FontWeight.bold, letterSpacing: 2)),
            const SizedBox(height: 10),
            Text("PUNTUACIÓN TOTAL: $_score OBTENIDA", style: const TextStyle(color: Colors.white60, fontSize: 16)),
            const SizedBox(height: 40),
            TextButton(
              onPressed: () => setState(() => _gameState = 'menu'),
              child: const Text("VOLVER AL MENÚ PRINCIPAL", style: TextStyle(color: Colors.cyanAccent, fontSize: 16)),
            )
          ],
        ),
      ),
    );
  }
}

// Pintor secundario especializado para el renderizado eficiente de fragmentos/esquirlas
class _ParticlePainter extends CustomPainter {
  final List<GameParticle> particles;
  _ParticlePainter({required this.particles});

  @override
  void paint(Canvas canvas, Size size) {
    for (var p in particles) {
      final paint = Paint()..color = p.color.withOpacity(p.life);
      canvas.drawRect(Rect.fromLTWH(p.x, p.y, 4, 4), paint); // Partículas cuadradas pixel art
    }
  }
  @override
  bool shouldRepaint(covariant _ParticlePainter oldDelegate) => true;
}