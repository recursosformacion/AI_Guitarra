import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:virtuoso_tuner/core/audio/tone_engine.dart';
import 'package:virtuoso_tuner/core/localization/app_localizations.dart';
import 'package:virtuoso_tuner/core/theme.dart';
import 'package:virtuoso_tuner/features/settings/settings_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  static const Map<String, int> _instrumentPrograms = {
    'Piano': 0,
    'Organo': 19,
    'Guitarra (nylon)': 24,
    'Guitarra (steel)': 25,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.settingsTitle,
          style: GoogleFonts.inter(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: ObsidianTheme.textOnSurface,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Device Status Info Banner
            Container(
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: ObsidianTheme.surfaceElevated,
                borderRadius: BorderRadius.circular(16.0),
                border: Border.all(color: ObsidianTheme.success.withOpacity(0.15)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.bluetooth_connected, color: ObsidianTheme.success),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          state.connectedDeviceName,
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: ObsidianTheme.textOnSurface,
                          ),
                        ),
                        Text(
                          l10n.statusLatency(state.latencyMs.toString()),
                          style: GoogleFonts.jetBrainsMono(
                            fontSize: 11,
                            color: ObsidianTheme.outline,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: ObsidianTheme.success.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      "84%",
                      style: GoogleFonts.jetBrainsMono(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: ObsidianTheme.success,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Reference Frequency Card
            Container(
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: ObsidianTheme.surfaceElevated,
                borderRadius: BorderRadius.circular(16.0),
                border: Border.all(color: Colors.white.withOpacity(0.05)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.settingsFrequency,
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: ObsidianTheme.outline,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "${state.referencePitch.toInt()} Hz",
                        style: GoogleFonts.inter(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: ObsidianTheme.primaryLight,
                        ),
                      ),
                      Row(
                        children: [
                          IconButton(
                            onPressed: () => notifier.setReferencePitch(state.referencePitch - 1),
                            icon: const Icon(Icons.remove),
                          ),
                          IconButton(
                            onPressed: () => notifier.setReferencePitch(state.referencePitch + 1),
                            icon: const Icon(Icons.add),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Slider(
                    value: state.referencePitch,
                    min: 430,
                    max: 450,
                    divisions: 20,
                    onChanged: notifier.setReferencePitch,
                    activeColor: ObsidianTheme.primary,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Temperament Selector Card
            Container(
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: ObsidianTheme.surfaceElevated,
                borderRadius: BorderRadius.circular(16.0),
                border: Border.all(color: Colors.white.withOpacity(0.05)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.settingsTemperament,
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: ObsidianTheme.outline,
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: state.temperament,
                    decoration: InputDecoration(
                      fillColor: ObsidianTheme.background,
                      filled: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    dropdownColor: ObsidianTheme.surfaceElevated,
                    onChanged: (val) {
                      if (val != null) notifier.setTemperament(val);
                    },
                    items: const [
                      DropdownMenuItem(
                        value: "Igual / Equal",
                        child: Text("Temperamento Igualitario / Temperament Igual"),
                      ),
                      DropdownMenuItem(
                        value: "Justo / Just",
                        child: Text("Entonación Justa / Entonació Justa"),
                      ),
                      DropdownMenuItem(
                        value: "Pitagórico / Pythagorean",
                        child: Text("Afinación Pitagórica / Pitagòrica"),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Latency Config Card
            Container(
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: ObsidianTheme.surfaceElevated,
                borderRadius: BorderRadius.circular(16.0),
                border: Border.all(color: Colors.white.withOpacity(0.05)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.settingsLatency,
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: ObsidianTheme.outline,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "${state.latencyMs} ms",
                        style: GoogleFonts.inter(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: ObsidianTheme.primaryLight,
                        ),
                      ),
                    ],
                  ),
                  Slider(
                    value: state.latencyMs.toDouble(),
                    min: 1,
                    max: 20,
                    divisions: 19,
                    onChanged: (val) => notifier.setLatency(val.toInt()),
                    activeColor: ObsidianTheme.primary,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Global audio backend and SoundFont selector
            Container(
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: ObsidianTheme.surfaceElevated,
                borderRadius: BorderRadius.circular(16.0),
                border: Border.all(color: Colors.white.withOpacity(0.05)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Motor de audio global',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: ObsidianTheme.outline,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: ChoiceChip(
                          label: const Text('Synth'),
                          selected: state.audioBackend == ToneBackend.synth,
                          onSelected: (selected) {
                            if (selected) {
                              notifier.setAudioBackend(ToneBackend.synth);
                            }
                          },
                          selectedColor: ObsidianTheme.primary,
                          labelStyle: GoogleFonts.inter(
                            color: state.audioBackend == ToneBackend.synth
                                ? Colors.black
                                : ObsidianTheme.textOnSurface,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ChoiceChip(
                          label: const Text('MIDI'),
                          selected: state.audioBackend == ToneBackend.midi,
                          onSelected: (selected) {
                            if (selected) {
                              notifier.setAudioBackend(ToneBackend.midi);
                            }
                          },
                          selectedColor: ObsidianTheme.primary,
                          labelStyle: GoogleFonts.inter(
                            color: state.audioBackend == ToneBackend.midi
                                ? Colors.black
                                : ObsidianTheme.textOnSurface,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      ElevatedButton.icon(
                        onPressed: state.midiLoading
                            ? null
                            : () async {
                                final result = await FilePicker.platform.pickFiles(
                                  type: FileType.custom,
                                  allowedExtensions: ['sf2'],
                                  withData: true,
                                );
                                if (result == null || result.files.isEmpty) return;
                                final picked = result.files.single;

                                await notifier.loadSoundfont(
                                  filePath: picked.path,
                                  bytes: picked.bytes,
                                  label: picked.name,
                                );

                                final updatedState = ref.read(settingsProvider);
                                if (!context.mounted || updatedState.audioStatusMessage == null) {
                                  return;
                                }

                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text(updatedState.audioStatusMessage!)),
                                  );
                              },
                        icon: const Icon(Icons.library_music_rounded),
                        label: Text(state.midiLoading ? 'Cargando...' : 'Cargar .sf2'),
                      ),
                      DropdownButton<int>(
                        value: state.midiProgram,
                        dropdownColor: ObsidianTheme.surfaceElevated,
                        items: _instrumentPrograms.entries
                            .map(
                              (e) => DropdownMenuItem<int>(
                                value: e.value,
                                child: Text(
                                  e.key,
                                  style: GoogleFonts.inter(
                                    color: ObsidianTheme.textOnSurface,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            notifier.setMidiProgram(value);
                          }
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    state.soundfontLabel == null
                        ? 'SoundFont: ninguno'
                        : 'SoundFont: ${state.soundfontLabel}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.jetBrainsMono(
                      fontSize: 11,
                      color: ObsidianTheme.outline,
                    ),
                  ),
                  if (state.audioStatusMessage != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Text(
                        state.audioStatusMessage!,
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: state.midiReady ? ObsidianTheme.success : ObsidianTheme.warning,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Language Picker Card
            Container(
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: ObsidianTheme.surfaceElevated,
                borderRadius: BorderRadius.circular(16.0),
                border: Border.all(color: Colors.white.withOpacity(0.05)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.settingsLanguage,
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: ObsidianTheme.outline,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: ChoiceChip(
                          label: const Text("Català"),
                          selected: state.locale.languageCode == 'ca',
                          onSelected: (selected) {
                            if (selected) {
                              notifier.setLocale(const Locale('ca'));
                            }
                          },
                          selectedColor: ObsidianTheme.primary,
                          labelStyle: GoogleFonts.inter(
                            color: state.locale.languageCode == 'ca' ? Colors.black : ObsidianTheme.textOnSurface,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ChoiceChip(
                          label: const Text("Español"),
                          selected: state.locale.languageCode == 'es',
                          onSelected: (selected) {
                            if (selected) {
                              notifier.setLocale(const Locale('es'));
                            }
                          },
                          selectedColor: ObsidianTheme.primary,
                          labelStyle: GoogleFonts.inter(
                            color: state.locale.languageCode == 'es' ? Colors.black : ObsidianTheme.textOnSurface,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
