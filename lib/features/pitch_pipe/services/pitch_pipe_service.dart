import 'package:flutter/foundation.dart';
import 'package:virtuoso_tuner/core/audio/tone_engine.dart';

class PitchPipeService {
  final ToneEngine _engine = ToneEngine.instance;
  bool _isPlaying = false;
  double _volume = 0.5;

  bool get isPlaying => _isPlaying;

  Future<void> init() async {}

  Future<void> playTone(double frequency) async {
    try {
      final targetFrequency = frequency.clamp(70.0, 1200.0);
      final targetVolume = _effectiveVolumeForFrequency(targetFrequency);

      await _engine.playContinuous(
        frequency: targetFrequency,
        volume: targetVolume,
      );
      _isPlaying = true;
    } catch (e) {
      debugPrint('Error playing tone: $e');
    }
  }

  Future<void> stopTone() async {
    if (!_isPlaying) return;
    try {
      await _engine.stop();
      _isPlaying = false;
    } catch (e) {
      debugPrint('Error stopping tone: $e');
    }
  }

  Future<void> shutdown() async {
    try {
      await _engine.stop();
    } catch (e) {
      debugPrint('Error shutting down tone engine: $e');
    } finally {
      _isPlaying = false;
    }
  }

  Future<void> setVolume(double volume) async {
    _volume = volume.clamp(0.0, 1.0);
    await _engine.setBaseVolume(_volume);
  }

  double _effectiveVolumeForFrequency(double frequency) {
    double compensation = 1.0;
    if (frequency < 120) {
      compensation = 1.65;
    } else if (frequency < 180) {
      compensation = 1.45;
    } else if (frequency < 260) {
      compensation = 1.25;
    }
    return (_volume * compensation).clamp(0.0, 1.0);
  }
}
