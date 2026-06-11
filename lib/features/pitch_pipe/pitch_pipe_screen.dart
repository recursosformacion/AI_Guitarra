import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:virtuoso_tuner/core/audio/tone_engine.dart';
import 'package:virtuoso_tuner/core/localization/app_localizations.dart';
import 'package:virtuoso_tuner/core/theme.dart';
import 'package:virtuoso_tuner/features/pitch_pipe/pitch_pipe_provider.dart';
import 'package:virtuoso_tuner/features/transposition/transposition_provider.dart';

class PitchPipeScreen extends ConsumerStatefulWidget {
  const PitchPipeScreen({super.key});

  @override
  ConsumerState<PitchPipeScreen> createState() => _PitchPipeScreenState();
}

class _PitchPipeScreenState extends ConsumerState<PitchPipeScreen> {
  final ToneEngine _toneEngine = ToneEngine.instance;
  bool _loadingSoundfont = false;
  int _selectedProgram = 0;

  static const Map<String, int> _instrumentPrograms = {
    'Piano': 0,
    'Organo': 19,
    'Guitarra (nylon)': 24,
    'Guitarra (steel)': 25,
  };

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(pitchPipeProvider);
    final notifier = ref.read(pitchPipeProvider.notifier);
    final l10n = AppLocalizations.of(context)!;
    final notes = TranspositionNotifier.notes;
    final usingMidi = _toneEngine.backend == ToneBackend.midi && _toneEngine.isMidiReady;

    final currentNoteName = notes[state.selectedNoteIndex];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.pitchPipeTitle,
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
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isCompact = constraints.maxWidth < 360;
            final noteFontSize = isCompact ? 64.0 : 84.0;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
            // Massive Active Note Indicator Card
            Container(
              padding: const EdgeInsets.all(32.0),
              decoration: BoxDecoration(
                color: ObsidianTheme.surfaceElevated,
                borderRadius: BorderRadius.circular(24.0),
                border: Border.all(color: Colors.white.withOpacity(0.05)),
                boxShadow: state.isPlaying
                    ? [
                        BoxShadow(
                          color: ObsidianTheme.primary.withOpacity(0.15),
                          blurRadius: 24,
                          spreadRadius: 2,
                        )
                      ]
                    : [],
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        currentNoteName,
                        style: GoogleFonts.inter(
                          fontSize: noteFontSize,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.04,
                          color: state.isPlaying
                              ? ObsidianTheme.primaryLight
                              : ObsidianTheme.textOnSurface,
                        ),
                      ),
                      Text(
                        state.activeVoice == SATBVoice.soprano
                            ? "5"
                            : state.activeVoice == SATBVoice.alto
                                ? "4"
                                : state.activeVoice == SATBVoice.tenor
                                    ? "3"
                                    : "2",
                        style: GoogleFonts.inter(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: ObsidianTheme.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    state.isPlaying
                        ? "${notifier.currentFrequency.toStringAsFixed(1)} Hz"
                        : "---",
                    style: GoogleFonts.jetBrainsMono(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: ObsidianTheme.outline,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Sustain control
            Container(
              padding: const EdgeInsets.all(12.0),
              decoration: BoxDecoration(
                color: ObsidianTheme.surfaceElevated,
                borderRadius: BorderRadius.circular(16.0),
                border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.sustain,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: ObsidianTheme.textOnSurface,
                    ),
                  ),
                  Switch(
                    value: state.sustain,
                    onChanged: notifier.setSustain,
                    activeTrackColor: ObsidianTheme.primary,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // MIDI backend controls
            Container(
              padding: const EdgeInsets.all(12.0),
              decoration: BoxDecoration(
                color: ObsidianTheme.surfaceElevated,
                borderRadius: BorderRadius.circular(16.0),
                border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Sonido instrumental (MIDI)',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: ObsidianTheme.textOnSurface,
                        ),
                      ),
                      Switch(
                        value: usingMidi,
                        onChanged: (enabled) {
                          if (enabled && !_toneEngine.isMidiReady) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Primero carga un archivo .sf2')),
                            );
                            return;
                          }
                          _toneEngine.setBackend(enabled ? ToneBackend.midi : ToneBackend.synth);
                          setState(() {});
                        },
                        activeTrackColor: ObsidianTheme.primary,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      ElevatedButton.icon(
                        onPressed: _loadingSoundfont
                            ? null
                            : () async {
                                setState(() {
                                  _loadingSoundfont = true;
                                });
                                try {
                                  final result = await FilePicker.platform.pickFiles(
                                    type: FileType.custom,
                                    allowedExtensions: ['sf2'],
                                    withData: true,
                                  );
                                  final picked = result?.files.single;
                                  if (picked == null) return;

                                  final ok = (picked.bytes != null && picked.bytes!.isNotEmpty)
                                      ? await _toneEngine.loadMidiSoundfontFromBytes(picked.bytes!)
                                      : await _toneEngine.loadMidiSoundfontFromFile(picked.path ?? '');
                                  if (!mounted) return;
                                  if (ok) {
                                    await _toneEngine.selectMidiProgram(_selectedProgram);
                                    _toneEngine.setBackend(ToneBackend.midi);
                                    setState(() {});
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('SoundFont cargado correctamente')),
                                    );
                                  } else {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'No se pudo cargar el SoundFont. Prueba otro .sf2 o revisa CMake 3.22.1 en Android.',
                                        ),
                                      ),
                                    );
                                  }
                                } finally {
                                  if (mounted) {
                                    setState(() {
                                      _loadingSoundfont = false;
                                    });
                                  }
                                }
                              },
                        icon: const Icon(Icons.library_music_rounded),
                        label: Text(_loadingSoundfont ? 'Cargando...' : 'Cargar .sf2'),
                      ),
                      DropdownButton<int>(
                        value: _selectedProgram,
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
                        onChanged: (value) async {
                          if (value == null) return;
                          setState(() {
                            _selectedProgram = value;
                          });
                          if (_toneEngine.isMidiReady) {
                            await _toneEngine.selectMidiProgram(value);
                          }
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Volume Slider Control
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
              decoration: BoxDecoration(
                color: ObsidianTheme.surfaceElevated,
                borderRadius: BorderRadius.circular(16.0),
                border: Border.all(color: Colors.white.withOpacity(0.05)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "${l10n.volume} (${(state.volume * 100).toInt()}%)",
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: ObsidianTheme.outline,
                    ),
                  ),
                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      activeTrackColor: ObsidianTheme.primary,
                      thumbColor: ObsidianTheme.primary,
                    ),
                    child: Slider(
                      value: state.volume,
                      onChanged: notifier.setVolume,
                      min: 0.0,
                      max: 1.0,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // SATB Voice Selector
            Container(
              padding: const EdgeInsets.all(4.0),
              decoration: BoxDecoration(
                color: ObsidianTheme.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(12.0),
              ),
              child: Row(
                children: [
                  _buildVoiceButton(context, SATBVoice.soprano, l10n.soprano, state.activeVoice, notifier),
                  _buildVoiceButton(context, SATBVoice.alto, l10n.alto, state.activeVoice, notifier),
                  _buildVoiceButton(context, SATBVoice.tenor, l10n.tenor, state.activeVoice, notifier),
                  _buildVoiceButton(context, SATBVoice.bass, l10n.bass, state.activeVoice, notifier),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // 3x4 Note Buttons Grid
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.3,
              ),
              itemCount: notes.length,
              itemBuilder: (context, index) {
                final isSelected = state.selectedNoteIndex == index;
                final isCurrentPlaying = isSelected && state.isPlaying;

                return Listener(
                  behavior: HitTestBehavior.opaque,
                  onPointerDown: (_) {
                    if (state.sustain) {
                      if (isSelected && state.isPlaying) {
                        notifier.stop();
                      } else {
                        notifier.triggerNotePress(index);
                      }
                    } else {
                      notifier.triggerNotePress(index);
                    }
                  },
                  onPointerUp: (_) {
                    notifier.triggerNoteRelease();
                  },
                  onPointerCancel: (_) {
                    notifier.triggerCancel();
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: isCurrentPlaying
                          ? ObsidianTheme.primary
                          : isSelected
                              ? ObsidianTheme.surfaceElevated
                              : ObsidianTheme.surface,
                      borderRadius: BorderRadius.circular(16.0),
                      border: Border.all(
                        color: isCurrentPlaying
                            ? ObsidianTheme.primaryLight
                            : isSelected
                                ? ObsidianTheme.primary.withOpacity(0.3)
                                : Colors.white.withOpacity(0.03),
                        width: 1.5,
                      ),
                      boxShadow: isCurrentPlaying
                          ? [
                              BoxShadow(
                                color: ObsidianTheme.primary.withOpacity(0.3),
                                blurRadius: 8,
                                spreadRadius: 1,
                              )
                            ]
                          : [],
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      notes[index],
                      style: GoogleFonts.inter(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: isCurrentPlaying
                            ? Colors.black
                            : isSelected
                                ? ObsidianTheme.primaryLight
                                : ObsidianTheme.textOnSurface,
                      ),
                    ),
                  ),
                );
              },
            ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildVoiceButton(
    BuildContext context,
    SATBVoice voice,
    String label,
    SATBVoice activeVoice,
    PitchPipeNotifier notifier,
  ) {
    final isSelected = voice == activeVoice;
    return Expanded(
      child: GestureDetector(
        onTap: () => notifier.selectVoice(voice),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10.0),
          decoration: BoxDecoration(
            color: isSelected ? ObsidianTheme.surfaceElevated : Colors.transparent,
            borderRadius: BorderRadius.circular(8.0),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              color: isSelected ? ObsidianTheme.primaryLight : ObsidianTheme.outline,
            ),
          ),
        ),
      ),
    );
  }
}
