import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:virtuoso_tuner/core/theme.dart';
import 'package:virtuoso_tuner/features/training/training_provider.dart';
import 'package:virtuoso_tuner/features/tuner/tuner_provider.dart';

class TrainingScreen extends ConsumerWidget {
  const TrainingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(trainingProvider);
    final notifier = ref.read(trainingProvider.notifier);
    final tunerState = ref.watch(tunerProvider);

    if (tunerState.detectedFrequency > 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        notifier.onDetected(tunerState.detectedFrequency);
      });
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Entrenamiento', style: GoogleFonts.inter(fontSize: 22, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: ObsidianTheme.surfaceElevated,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Estado', style: GoogleFonts.jetBrainsMono(fontSize: 12, color: ObsidianTheme.outline)),
                  const SizedBox(height: 8),
                  Text(state.statusText, style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 12),
                  Text('Aciertos: ${state.matchedSteps}/${state.scale.isEmpty ? 0 : state.scale.length}',
                      style: GoogleFonts.jetBrainsMono(color: ObsidianTheme.primary)),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _voiceChip('Soprano', 0, state.voiceIndex, notifier),
                _voiceChip('Alto', 1, state.voiceIndex, notifier),
                _voiceChip('Tenor', 2, state.voiceIndex, notifier),
                _voiceChip('Bajo', 3, state.voiceIndex, notifier),
              ],
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: state.phase == TrainingPhase.playingScale ? null : notifier.startExercise,
              icon: const Icon(Icons.play_circle_fill_rounded),
              label: const Text('Reproducir escala y escuchar'),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: notifier.reset,
              icon: const Icon(Icons.restart_alt_rounded),
              label: const Text('Reset'),
            ),
            const SizedBox(height: 20),
            if (state.phase == TrainingPhase.listening)
              Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Text(
                  'Tiempo de escucha: ${state.listeningSecondsLeft}s',
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 12,
                    color: ObsidianTheme.warning,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            if (state.phase == TrainingPhase.listening)
              Text(
                tunerState.detectedFrequency > 0
                    ? 'Detectado: ${tunerState.noteName}${tunerState.octave} (${tunerState.detectedFrequency.toStringAsFixed(1)} Hz)'
                    : 'Esperando nota...',
                style: GoogleFonts.inter(fontSize: 14, color: ObsidianTheme.outline),
              ),
            if (state.phase == TrainingPhase.completed)
              Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Text(
                  'Comparadas: ${state.comparedSteps}/${state.scale.length}',
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 13,
                    color: ObsidianTheme.success,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _voiceChip(String label, int index, int selected, TrainingNotifier notifier) {
    final active = selected == index;
    return ChoiceChip(
      label: Text(label),
      selected: active,
      onSelected: (_) => notifier.selectVoice(index),
    );
  }
}
