import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:virtuoso_tuner/core/audio/note_utils.dart';
import 'package:virtuoso_tuner/core/audio/tone_engine.dart';
import 'package:virtuoso_tuner/features/tuner/tuner_provider.dart';

enum TrainingPhase { idle, playingScale, listening, completed }

class TrainingState {
  final TrainingPhase phase;
  final int voiceIndex;
  final int expectedStep;
  final int matchedSteps;
  final String statusText;
  final List<double> scale;
  final int comparedSteps;
  final int listeningSecondsLeft;

  const TrainingState({
    required this.phase,
    required this.voiceIndex,
    required this.expectedStep,
    required this.matchedSteps,
    required this.statusText,
    required this.scale,
    required this.comparedSteps,
    required this.listeningSecondsLeft,
  });

  TrainingState copyWith({
    TrainingPhase? phase,
    int? voiceIndex,
    int? expectedStep,
    int? matchedSteps,
    String? statusText,
    List<double>? scale,
    int? comparedSteps,
    int? listeningSecondsLeft,
  }) {
    return TrainingState(
      phase: phase ?? this.phase,
      voiceIndex: voiceIndex ?? this.voiceIndex,
      expectedStep: expectedStep ?? this.expectedStep,
      matchedSteps: matchedSteps ?? this.matchedSteps,
      statusText: statusText ?? this.statusText,
      scale: scale ?? this.scale,
      comparedSteps: comparedSteps ?? this.comparedSteps,
      listeningSecondsLeft: listeningSecondsLeft ?? this.listeningSecondsLeft,
    );
  }
}

class TrainingNotifier extends StateNotifier<TrainingState> {
  final Ref _ref;
  final ToneEngine _engine = ToneEngine.instance;
  Timer? _listeningTimer;
  static const int _listeningWindowSeconds = 12;

  TrainingNotifier(this._ref)
      : super(const TrainingState(
          phase: TrainingPhase.idle,
          voiceIndex: 0,
          expectedStep: 0,
          matchedSteps: 0,
          statusText: 'Pulsa reproducir escala para empezar',
          scale: [],
          comparedSteps: 0,
          listeningSecondsLeft: 0,
        ));

  static const _voiceLabels = ['Soprano', 'Alto', 'Tenor', 'Bajo'];

  void selectVoice(int index) {
    state = state.copyWith(voiceIndex: index.clamp(0, 3));
  }

  Future<void> startExercise() async {
    _listeningTimer?.cancel();

    final octaveShift = switch (state.voiceIndex) {
      0 => 1,
      1 => 0,
      2 => -1,
      _ => -1,
    };

    final scale = NoteUtils.majorScaleFrom(0, octaveShift: octaveShift);
    state = state.copyWith(
      phase: TrainingPhase.playingScale,
      statusText: 'Reproduciendo escala de calentamiento...',
      expectedStep: 0,
      matchedSteps: 0,
      scale: scale,
      comparedSteps: 0,
      listeningSecondsLeft: _listeningWindowSeconds,
    );

    for (final note in scale) {
      await _engine.playPulse(
        frequency: note,
        duration: const Duration(milliseconds: 420),
        volume: 0.42,
      );
      await Future<void>.delayed(const Duration(milliseconds: 90));
    }

    await _engine.stop();

    await _ref.read(tunerProvider.notifier).startListening();
    state = state.copyWith(
      phase: TrainingPhase.listening,
      statusText: 'Ahora calla la app: repite tu escala. Escuchando...',
      listeningSecondsLeft: _listeningWindowSeconds,
    );

    _listeningTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted || state.phase != TrainingPhase.listening) {
        timer.cancel();
        return;
      }

      final next = state.listeningSecondsLeft - 1;
      if (next <= 0) {
        timer.cancel();
        unawaited(_finishComparison());
      } else {
        state = state.copyWith(listeningSecondsLeft: next);
      }
    });
  }

  void onDetected(double frequency) {
    if (state.phase != TrainingPhase.listening) return;
    if (state.expectedStep >= state.scale.length) return;

    final expected = state.scale[state.expectedStep];
    final cents = 1200 * (frequency / expected).log2();
    if (cents.abs() <= 35) {
      final nextStep = state.expectedStep + 1;
      state = state.copyWith(
        expectedStep: nextStep,
        matchedSteps: state.matchedSteps + 1,
        comparedSteps: nextStep,
        statusText: nextStep >= state.scale.length
            ? 'Escala detectada. Comparando resultado...'
            : 'Correcto, siguiente nota...',
      );

      if (nextStep >= state.scale.length) {
        _listeningTimer?.cancel();
        unawaited(_finishComparison());
      }
    }
  }

  Future<void> _finishComparison() async {
    await _ref.read(tunerProvider.notifier).stopListening();

    final compared = state.comparedSteps;
    final total = state.scale.length;
    final score = total == 0 ? 0 : ((compared / total) * 100).round();

    state = state.copyWith(
      phase: TrainingPhase.completed,
      listeningSecondsLeft: 0,
      statusText: 'Comparación final: $score% ($compared/$total notas correctas)',
    );
  }

  Future<void> reset() async {
    _listeningTimer?.cancel();
    await _ref.read(tunerProvider.notifier).stopListening();
    state = state.copyWith(
      phase: TrainingPhase.idle,
      expectedStep: 0,
      matchedSteps: 0,
      statusText: 'Pulsa reproducir escala para empezar',
      scale: const [],
      comparedSteps: 0,
      listeningSecondsLeft: 0,
    );
  }

  @override
  void dispose() {
    _listeningTimer?.cancel();
    super.dispose();
  }

  String get currentVoiceLabel => _voiceLabels[state.voiceIndex];
}

final trainingProvider = StateNotifierProvider<TrainingNotifier, TrainingState>((ref) {
  return TrainingNotifier(ref);
});

extension on double {
  double log2() => (this > 0) ? (log(this) / log(2.0)) : 0;
}
