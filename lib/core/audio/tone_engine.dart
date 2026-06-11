import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:sound_generator/sound_generator.dart';
import 'package:sound_generator/waveTypes.dart';
import 'package:virtuoso_tuner/core/audio/instrument_engine.dart';

enum ToneBackend { synth, midi }

class ToneEngine {
  ToneEngine._();

  static final ToneEngine instance = ToneEngine._();

  static const int _sampleRate = 44100;
  final InstrumentEngine _instrument = InstrumentEngine.instance;
  bool _initialized = false;
  bool _playing = false;
  double _volume = 0.5;
  double _lastFrequency = 440.0;
  int _opToken = 0;
  ToneBackend _backend = ToneBackend.synth;

  ToneBackend get backend => _backend;
  bool get isMidiReady => _instrument.isReady;

  Future<bool> loadMidiSoundfontFromFile(String filePath) async {
    final ok = await _instrument.loadSoundfontFile(filePath, bank: 0, program: 0);
    if (ok) {
      _backend = ToneBackend.midi;
    }
    return ok;
  }

  Future<bool> loadMidiSoundfontFromBytes(Uint8List data) async {
    final ok = await _instrument.loadSoundfontBytes(data, bank: 0, program: 0);
    if (ok) {
      _backend = ToneBackend.midi;
    }
    return ok;
  }

  Future<bool> selectMidiProgram(int program, {int bank = 0}) async {
    return _instrument.selectInstrument(program: program, bank: bank);
  }

  void setBackend(ToneBackend backend) {
    if (backend == ToneBackend.midi && !_instrument.isReady) {
      _backend = ToneBackend.synth;
      return;
    }
    _backend = backend;
  }

  Future<void> _startTone(double frequency, double volume) async {
    final targetFrequency = frequency.clamp(60.0, 1400.0);
    final targetVolume = volume.clamp(0.0, 1.0);

    if (!_playing) {
      SoundGenerator.setFrequency(targetFrequency);
      SoundGenerator.play();
      _playing = true;
    } else if ((targetFrequency - _lastFrequency).abs() > 0.01) {
      SoundGenerator.setFrequency(targetFrequency);
    }

    _lastFrequency = targetFrequency;
    SoundGenerator.setVolume(targetVolume);
  }

  Future<void> _ensureInitialized() async {
    if (_initialized) return;
    await SoundGenerator.init(_sampleRate);
    SoundGenerator.setWaveType(waveTypes.SINUSOIDAL);
    SoundGenerator.setVolume(0.0);
    _initialized = true;
  }

  Future<void> setBaseVolume(double volume) async {
    _volume = volume.clamp(0.0, 1.0);
    if (_backend == ToneBackend.midi) return;
    if (!_initialized || !_playing) return;
    SoundGenerator.setVolume(_volume);
  }

  Future<void> playContinuous({required double frequency, double? volume}) async {
    ++_opToken;
    if (_backend == ToneBackend.midi && _instrument.isReady) {
      await _instrument.playFrequencyContinuous(
        frequency,
        volume: (volume ?? _volume).clamp(0.0, 1.0),
      );
      return;
    }
    try {
      await _ensureInitialized();
      await _startTone(frequency, volume ?? _volume);
    } catch (e) {
      debugPrint('ToneEngine playContinuous error: $e');
    }
  }

  Future<void> playPulse({
    required double frequency,
    Duration duration = const Duration(milliseconds: 120),
    double? volume,
  }) async {
    final token = ++_opToken;
    if (_backend == ToneBackend.midi && _instrument.isReady) {
      await _instrument.playFrequencyPulse(
        frequency,
        volume: (volume ?? _volume).clamp(0.0, 1.0),
        duration: duration,
      );
      return;
    }

    try {
      await _ensureInitialized();
      await _startTone(frequency, volume ?? _volume);
    } catch (e) {
      debugPrint('ToneEngine playPulse start error: $e');
      return;
    }

    await Future<void>.delayed(duration);
    if (token != _opToken) return;
    await stop();
  }

  Future<void> stop() async {
    ++_opToken;
    await _instrument.stop();

    if (_backend == ToneBackend.midi && _instrument.isReady) {
      return;
    }

    if (!_initialized || !_playing) return;
    try {
      SoundGenerator.setVolume(0.0);
      SoundGenerator.stop();
    } catch (e) {
      debugPrint('ToneEngine stop error: $e');
    } finally {
      _playing = false;
    }
  }
}
