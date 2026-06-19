import 'package:flutter/scheduler.dart';

class GameEngine {
  late Ticker _ticker;
  Duration _lastElapsed = Duration.zero;
  
  Function(double dt)? onUpdate;
  Function()? onRender;

  void start() {
    _ticker = Ticker((elapsed) {
      if (_lastElapsed == Duration.zero) {
        _lastElapsed = elapsed;
        return;
      }
      
      final double dt = (elapsed.inMicroseconds - _lastElapsed.inMicroseconds) / 1000000.0;
      _lastElapsed = elapsed;

      if (onUpdate != null) onUpdate!(dt);
      if (onRender != null) onRender!();
    });
    _ticker.start();
  }

  void stop() {
    _ticker.stop();
  }

  void dispose() {
    _ticker.dispose();
  }
}