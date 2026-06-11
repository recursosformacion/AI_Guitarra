import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:virtuoso_tuner/features/pitch_pipe/services/pitch_pipe_service.dart';

enum SATBVoice { soprano, alto, tenor, bass }

class PitchPipeState {
  final int selectedNoteIndex;
  final SATBVoice activeVoice;
  final bool isPlaying;
  final bool sustain;
  final double volume;

  PitchPipeState({
    required this.selectedNoteIndex,
    required this.activeVoice,
    required this.isPlaying,
    required this.sustain,
    required this.volume,
  });

  PitchPipeState copyWith({
    int? selectedNoteIndex,
    SATBVoice? activeVoice,
    bool? isPlaying,
    bool? sustain,
    double? volume,
  }) {
    return PitchPipeState(
      selectedNoteIndex: selectedNoteIndex ?? this.selectedNoteIndex,
      activeVoice: activeVoice ?? this.activeVoice,
      isPlaying: isPlaying ?? this.isPlaying,
      sustain: sustain ?? this.sustain,
      volume: volume ?? this.volume,
    );
  }
}

class PitchPipeNotifier extends StateNotifier<PitchPipeState> {
  final PitchPipeService _service;
  static const double _stableMinFrequencyHz = 70.0;

  PitchPipeNotifier(this._service)
      : super(PitchPipeState(
          selectedNoteIndex: 0, // 'Do'
          activeVoice: SATBVoice.alto, // Default to Alto (Octave 4)
          isPlaying: false,
          sustain: false,
          volume: 0.5,
        ));

  static const List<double> baseFrequencies = [
    261.63, // Do (C4)
    277.18, // Do# (C#4)
    293.66, // Re (D4)
    311.13, // Re# (D#4)
    329.63, // Mi (E4)
    349.23, // Fa (F4)
    369.99, // Fa# (F#4)
    392.00, // Sol (G4)
    415.30, // Sol# (G#4)
    440.00, // La (A4)
    466.16, // La# (A#4)
    493.88, // Si (B4)
  ];

  double get currentFrequency {
    final base = baseFrequencies[state.selectedNoteIndex];
    final double computed;
    switch (state.activeVoice) {
      case SATBVoice.soprano:
        computed = base * 2.0; // Octave 5
        break;
      case SATBVoice.alto:
        computed = base * 1.0; // Octave 4
        break;
      case SATBVoice.tenor:
        computed = base * 0.5; // Octave 3
        break;
      case SATBVoice.bass:
        computed = base * 0.25; // Octave 2
        break;
    }

    // Some Android audio paths become unstable at very low tones.
    // Keep a safe floor to avoid hangs on extreme lows like C2.
    return computed < _stableMinFrequencyHz ? _stableMinFrequencyHz : computed;
  }

  void selectNote(int index) {
    state = state.copyWith(selectedNoteIndex: index % 12);
    if (state.isPlaying) {
      unawaited(_service.playTone(currentFrequency));
    }
  }

  void selectVoice(SATBVoice voice) {
    state = state.copyWith(activeVoice: voice);
    if (state.isPlaying) {
      unawaited(_service.playTone(currentFrequency));
    }
  }

  void setSustain(bool value) {
    state = state.copyWith(sustain: value);
    if (!value && state.isPlaying) {
      stop();
    }
  }

  void setVolume(double value) {
    state = state.copyWith(volume: value);
    _service.setVolume(value);
  }

  Future<void> start() async {
    state = state.copyWith(isPlaying: true);
    await _service.playTone(currentFrequency);
  }

  Future<void> stop() async {
    state = state.copyWith(isPlaying: false);
    await _service.stopTone();
  }

  Future<void> triggerNotePress(int index) async {
    state = state.copyWith(
      selectedNoteIndex: index % 12,
      isPlaying: true,
    );
    await _service.playTone(currentFrequency);
  }

  Future<void> triggerNoteRelease() async {
    if (state.sustain) return;
    await stop();
  }

  Future<void> triggerCancel() async {
    if (state.sustain) return;
    await stop();
  }

  @override
  void dispose() {
    unawaited(_service.shutdown());
    super.dispose();
  }
}

final pitchPipeServiceProvider = Provider<PitchPipeService>((ref) {
  return PitchPipeService();
});

final pitchPipeProvider =
    StateNotifierProvider<PitchPipeNotifier, PitchPipeState>((ref) {
  final service = ref.watch(pitchPipeServiceProvider);
  return PitchPipeNotifier(service);
});
