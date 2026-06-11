import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:virtuoso_tuner/core/localization/app_localizations.dart';
import 'package:virtuoso_tuner/core/theme.dart';
import 'package:virtuoso_tuner/features/tuner/tuner_provider.dart';
import 'package:virtuoso_tuner/features/tuner/widgets/tuner_needle_gauge.dart';
import 'package:virtuoso_tuner/features/transposition/transposition_provider.dart';
import 'package:virtuoso_tuner/features/settings/settings_provider.dart';

class DashboardScreen extends ConsumerWidget {
  final ValueChanged<int> onNavigateToTab;

  const DashboardScreen({
    super.key,
    required this.onNavigateToTab,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tunerState = ref.watch(tunerProvider);
    final transpositionState = ref.watch(transpositionProvider);
    final settingsState = ref.watch(settingsProvider);
    final l10n = AppLocalizations.of(context)!;
    final notes = TranspositionNotifier.notes;

    final origNote = notes[transpositionState.originalNoteIndex];
    final targNote = notes[transpositionState.targetNoteIndex];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.appName,
          style: GoogleFonts.inter(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: ObsidianTheme.textOnSurface,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: () {
            Scaffold.of(context).openDrawer();
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => onNavigateToTab(5), // Nav to settings tab
          ),
        ],
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Status bar connection tag
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
              decoration: BoxDecoration(
                color: ObsidianTheme.surfaceElevated,
                borderRadius: BorderRadius.circular(12.0),
                border: Border.all(color: Colors.white.withOpacity(0.03)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: ObsidianTheme.success,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        l10n.statusConnected,
                        style: GoogleFonts.jetBrainsMono(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: ObsidianTheme.success,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    l10n.statusLatency(settingsState.latencyMs.toString()),
                    style: GoogleFonts.jetBrainsMono(
                      fontSize: 10,
                      color: ObsidianTheme.outline,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Guitar Tuner Overview Card
            GestureDetector(
              onTap: () => onNavigateToTab(1), // Nav to tuner tab
              child: Container(
                padding: const EdgeInsets.all(20.0),
                decoration: BoxDecoration(
                  color: ObsidianTheme.surfaceElevated,
                  borderRadius: BorderRadius.circular(24.0),
                  border: Border.all(color: Colors.white.withOpacity(0.05)),
                  boxShadow: [
                    BoxShadow(
                      color: ObsidianTheme.primary.withOpacity(0.05),
                      blurRadius: 16,
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.mic, color: ObsidianTheme.primary, size: 20),
                            const SizedBox(width: 8),
                            Text(
                              l10n.navTuner.toUpperCase(),
                              style: GoogleFonts.jetBrainsMono(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: ObsidianTheme.primaryLight,
                              ),
                            ),
                          ],
                        ),
                        if (tunerState.isListening)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: ObsidianTheme.success.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              l10n.statusLive,
                              style: GoogleFonts.jetBrainsMono(
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                                color: ObsidianTheme.success,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Column(
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  tunerState.noteName,
                                  style: GoogleFonts.inter(
                                    fontSize: 54,
                                    fontWeight: FontWeight.w900,
                                    color: tunerState.isInTune
                                        ? ObsidianTheme.success
                                        : ObsidianTheme.textOnSurface,
                                  ),
                                ),
                                if (tunerState.octave > 0)
                                  Text(
                                    tunerState.octave.toString(),
                                    style: GoogleFonts.inter(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: ObsidianTheme.primary,
                                    ),
                                  ),
                              ],
                            ),
                            Text(
                              tunerState.detectedFrequency > 0
                                  ? "${tunerState.detectedFrequency.toStringAsFixed(1)} Hz"
                                  : "---",
                              style: GoogleFonts.jetBrainsMono(
                                fontSize: 11,
                                color: ObsidianTheme.outline,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(
                          width: 140,
                          height: 90,
                          child: TunerNeedleGauge(
                            centDeviation: tunerState.centDeviation,
                            isInTune: tunerState.isInTune,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Transposition Ruler Overview Card
            GestureDetector(
              onTap: () => onNavigateToTab(3), // Nav to ruler tab
              child: Container(
                padding: const EdgeInsets.all(20.0),
                decoration: BoxDecoration(
                  color: ObsidianTheme.surfaceElevated,
                  borderRadius: BorderRadius.circular(24.0),
                  border: Border.all(color: Colors.white.withOpacity(0.05)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.straighten_rounded, color: ObsidianTheme.success, size: 20),
                            const SizedBox(width: 8),
                            Text(
                              l10n.rulerTitle.toUpperCase(),
                              style: GoogleFonts.jetBrainsMono(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: ObsidianTheme.success,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          l10n.rulerCapo(transpositionState.capo.toString()),
                          style: GoogleFonts.jetBrainsMono(
                            fontSize: 10,
                            color: ObsidianTheme.outline,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.originalKey,
                                style: GoogleFonts.jetBrainsMono(
                                  fontSize: 8,
                                  color: ObsidianTheme.outline,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                "$origNote Major",
                                style: GoogleFonts.inter(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: ObsidianTheme.textOnSurface,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.arrow_forward, color: ObsidianTheme.primary, size: 20),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.targetKey,
                                style: GoogleFonts.jetBrainsMono(
                                  fontSize: 8,
                                  color: ObsidianTheme.outline,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                "$targNote Major",
                                style: GoogleFonts.inter(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: ObsidianTheme.success,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Quick Access grid row (Metronome, Library)
            Row(
              children: [
                Expanded(
                  child: _buildQuickAccessCard(
                    Icons.av_timer_rounded,
                    l10n.quickAccessMetronome,
                    l10n.bpmValue(120),
                    ObsidianTheme.primary,
                    () => onNavigateToTab(5),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildQuickAccessCard(
                    Icons.fitness_center_rounded,
                    l10n.quickAccessTraining,
                    l10n.scales,
                    ObsidianTheme.warning,
                    () => onNavigateToTab(6),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildQuickAccessCard(
                    Icons.library_music_rounded,
                    l10n.quickAccessLibrary,
                    l10n.presets,
                    ObsidianTheme.success,
                    () => onNavigateToTab(4), // Navigate to sheet music library (score reader)
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(child: SizedBox.shrink()),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickAccessCard(
    IconData icon,
    String title,
    String subtitle,
    Color activeColor,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16.0),
      child: Container(
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          color: ObsidianTheme.surfaceElevated,
          borderRadius: BorderRadius.circular(16.0),
          border: Border.all(color: Colors.white.withOpacity(0.03)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10.0),
              decoration: BoxDecoration(
                color: activeColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: activeColor, size: 24),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: ObsidianTheme.textOnSurface,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: GoogleFonts.jetBrainsMono(
                      fontSize: 10,
                      color: ObsidianTheme.outline,
                    ),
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
