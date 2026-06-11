import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:virtuoso_tuner/core/theme.dart';
import 'package:virtuoso_tuner/core/localization/app_localizations.dart';
import 'package:virtuoso_tuner/features/metronome/metronome_provider.dart';

class MetronomeScreen extends ConsumerWidget {
  const MetronomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final state = ref.watch(metronomeProvider);
    final notifier = ref.read(metronomeProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.metronomeTitle,
          style: GoogleFonts.inter(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 80),
        color: state.flashPulse ? Colors.white.withValues(alpha: 0.22) : Colors.transparent,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: ObsidianTheme.surfaceElevated,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
                ),
                child: Column(
                  children: [
                    Text(l10n.metronomeTempo, style: GoogleFonts.jetBrainsMono(color: ObsidianTheme.outline)),
                    const SizedBox(height: 8),
                    Text('${state.bpm}', style: GoogleFonts.inter(fontSize: 64, fontWeight: FontWeight.w900)),
                    Text(l10n.metronomeBpm, style: GoogleFonts.jetBrainsMono(color: ObsidianTheme.primary)),
                    Slider(
                      value: state.bpm.toDouble(),
                      min: 40,
                      max: 240,
                      onChanged: notifier.setBpm,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _switchTile(l10n.metronomeSound, state.soundEnabled, notifier.toggleSound),
              _switchTile(l10n.metronomeScreenFlash, state.screenFlashEnabled, notifier.toggleScreenFlash),
              _switchTile(l10n.metronomeFlashLed, state.flashLedEnabled, notifier.toggleFlashLed),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: state.isRunning ? null : notifier.start,
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: Text(l10n.metronomeStart),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.red.withValues(alpha: 0.2)),
                      onPressed: state.isRunning ? notifier.stop : null,
                      icon: const Icon(Icons.stop_rounded),
                      label: Text(l10n.metronomeStop),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _switchTile(String label, bool value, ValueChanged<bool> onChanged) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: ObsidianTheme.surfaceElevated,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Switch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}
