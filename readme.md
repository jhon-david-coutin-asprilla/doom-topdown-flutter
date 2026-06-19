# DOOM 2D - Procedural Retro Engine

Este proyecto es un videojuego de disparos en perspectiva *Top-Down* desarrollado de forma nativa en **Flutter** utilizando Dart. El motor gráfico, el sistema de colisiones por ejes, las mecánicas de las armas y la Inteligencia Artificial (IA) de los enemigos han sido programados **100% de manera procedural mediante matemática de vectores y geometría**, sin usar motores externos (como Flame) ni sprites de imágenes externas.

---

## 🚀 Instrucciones de Instalación y Ejecución

Sigue estos pasos para clonar, configurar y ejecutar el proyecto localmente:

1. **Instalar dependencias del proyecto:**
   Descarga todos los paquetes necesarios declarados en el archivo `pubspec.yaml`.
   ```bash
   flutter pub get 

   Ejecutar el videojuego:

Para iniciar el juego en el navegador web (Chrome):

Bash
flutter run -d chrome
Para compilar la versión final para dispositivos móviles Android:

Bash
flutter build apk --release

Mecánicas del Juego y Controles
Movimiento: Teclas W, A, S, D o Flechas Direccionales del teclado.

Disparar: Barra Espaciadora (Space).

Selector de Armas (HUD):

1: Pistola estándar (Proyectil lineal de cadencia media).

2: Escopeta (Triple perdigón calculado con rotación de matrices en abanico).

3: Rifle de Plasma (Ráfagas ultrarrápidas de alta velocidad).

Daño Ambiental: Evita pisar las zonas verdes de ácido radiactivo.
![alt text](<Captura de pantalla 2026-06-18 222327.png>)
![alt text](<Captura de pantalla 2026-06-18 222355.png>) 
![alt text](<Captura de pantalla 2026-06-18 222409.png>) 
![alt text](<Captura de pantalla 2026-06-18 222428.png>) 
![alt text](<Captura de pantalla 2026-06-18 222457.png>)




Explicación del Game Loop (Bucle de Juego)El núcleo de este videojuego se basa en un Game Loop personalizado, completamente desacoplado del árbol de renderizado tradicional de los widgets síncronos de Flutter.Se implementó a través de una clase de motor independiente (GameEngine) que aprovecha el mecanismo de sincronización Ticker de la infraestructura nativa (SchedulerBinding).Componentes Clave de la Implementación:Cálculo de Tiempo Delta (dt): En cada fotograma, el bucle calcula la diferencia de tiempo exacta en segundos (dt) transcurrida desde el frame anterior. Esto garantiza que la velocidad del jugador, los proyectiles y los enemigos sea independiente de la potencia del hardware (corriendo homogéneamente a 60 FPS estables tanto en PC como en celulares).Fase de Actualización Lógica (onUpdate): Aquí se procesan cíclicamente las físicas del mundo físico del juego antes de pintar:Colisiones AABB por Ejes Separados: Se evalúa de manera independiente la posición tentativa horizontal (nextX) y vertical (nextY) contra la matriz de Tiles de GameLevel para evitar que las entidades atraviesen los muros.Inteligencia Artificial Procedural: Los enemigos calculan la distancia geométrica al jugador aplicando el Teorema de Pitágoras ($\sqrt{\Delta x^2 + \Delta y^2}$). Los enemigos cuerpo a cuerpo persiguen en línea recta, mientras que los enemigos a distancia se aproximan y se detienen a un rango seguro para disparar.Manejo de Impactos y Efectos: Si el radio de una bala interseca el radio de un demonio, el enemigo pierde salud. Al llegar a 0, se remueve de la memoria y se instancia una ráfaga de fragmentos aleatorios (GameParticle).Fase de Renderizado Gráfico: Tras actualizar el estado lúdico dentro del setState(), se invoca de inmediato el método paint del CustomPainter. Este redibuja todas las entidades geométricas capa por capa utilizando operaciones primitivas directas (canvas.drawCircle, canvas.drawRect), garantizando un rendimiento gráfico óptimo.