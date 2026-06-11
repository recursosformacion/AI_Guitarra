import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:virtuoso_tuner/core/audio/tone_engine.dart';

class MetronomeState {
  final int bpm;
  final bool isRunning;
  final bool soundEnabled;
  final bool screenFlashEnabled;
  final bool flashLedEnabled;
  final bool flashPulse;

  const MetronomeState({
    required this.bpm,
    required this.isRunning,
    required this.soundEnabled,
    required this.screenFlashEnabled,
    required this.flashLedEnabled,
    required this.flashPulse,
  });

  MetronomeState copyWith({
    int? bpm,
    bool? isRunning,
    bool? soundEnabled,
    bool? screenFlashEnabled,
    bool? flashLedEnabled,
    bool? flashPulse,
  }) {
    return MetronomeState(
      bpm: bpm ?? this.bpm,
      isRunning: isRunning ?? this.isRunning,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      screenFlashEnabled: screenFlashEnabled ?? this.screenFlashEnabled,
      flashLedEnabled: flashLedEnabled ?? this.flashLedEnabled,
      flashPulse: flashPulse ?? this.flashPulse,
    );
  }
}

class MetronomeNotifier extends StateNotifier<MetronomeState> {
  final ToneEngine _engine = ToneEngine.instance;
  Timer? _beatTimer;
  final Stopwatch _clock = Stopwatch();
  int _beatIndex = 0;

  MetronomeNotifier()
      : super(const MetronomeState(
          bpm: 120,
          isRunning: false,
          soundEnabled: true,
          screenFlashEnabled: false,
          flashLedEnabled: false,
          flashPulse: false,
        ));

  void setBpm(double value) {
    final bpm = value.round().clamp(40, 240);
    state = state.copyWith(bpm: bpm);
    if (state.isRunning) {
      stop();
      start();
    }
  }

  void toggleSound(bool enabled) {
    state = state.copyWith(soundEnabled: enabled);
  }

  void toggleScreenFlash(bool enabled) {
    state = state.copyWith(screenFlashEnabled: enabled);
  }

  void toggleFlashLed(bool enabled) {
    // Placeholder: hardware flash requires dedicated plugin and capability checks.
    state = state.copyWith(flashLedEnabled: enabled);
  }

  void start() {
    if (state.isRunning) return;
    state = state.copyWith(isRunning: true);

    _beatIndex = 0;
    _clock
      ..reset()
      ..start();
    _scheduleNextBeat();
  }

  void _scheduleNextBeat() {
    if (!state.isRunning) return;

    final beatMs = 60000 / state.bpm;
    final targetMs = (_beatIndex * beatMs).round();
    final delayMs = (targetMs - _clock.elapsedMilliseconds).clamp(0, 1000000);

    _beatTimer?.cancel();
    _beatTimer = Timer(Duration(milliseconds: delayMs), () {
      if (!mounted || !state.isRunning) return;
      _onBeat();
      _beatIndex += 1;
      _scheduleNextBeat();
    });
  }

  Future<void> _onBeat() async {
    if (state.soundEnabled) {
      unawaited(_engine.playPulse(
        frequency: 1100,
        duration: const Duration(milliseconds: 50),
        volume: 0.5,
      ));
    }

    if (state.screenFlashEnabled) {
      state = state.copyWith(flashPulse: true);
      Future<void>.delayed(const Duration(milliseconds: 80), () {
        if (!mounted) return;
        state = state.copyWith(flashPulse: false);
      });
    }
  }

  Future<void> stop() async {
    _beatTimer?.cancel();
    _beatTimer = null;
    _clock.stop();
    _beatIndex = 0;
    state = state.copyWith(isRunning: false, flashPulse: false);
    await _engine.stop();
  }

  @override
  void dispose() {
    _beatTimer?.cancel();
    _engine.stop();
    super.dispose();
  }
}

final metronomeProvider = StateNotifierProvider<MetronomeNotifier, MetronomeState>((ref) {
  return MetronomeNotifier();
});
