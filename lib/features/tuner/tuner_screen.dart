import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:virtuoso_tuner/core/localization/app_localizations.dart';
import 'package:virtuoso_tuner/core/theme.dart';
import 'package:virtuoso_tuner/features/tuner/tuner_provider.dart';
import 'package:virtuoso_tuner/features/tuner/widgets/tuner_needle_gauge.dart';

class TunerScreen extends ConsumerStatefulWidget {
  const TunerScreen({super.key});

  @override
  ConsumerState<TunerScreen> createState() => _TunerScreenState();
}

class _TunerScreenState extends ConsumerState<TunerScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(tunerProvider.notifier).startListening();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(tunerProvider);
    final notifier = ref.read(tunerProvider.notifier);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.navTuner,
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
            // Live Status Indicator Row
            Container(
              padding: const EdgeInsets.symmetric(vertical: 6.0, horizontal: 12.0),
              decoration: BoxDecoration(
                color: state.isListening
                    ? ObsidianTheme.success.withOpacity(0.1)
                    : ObsidianTheme.surfaceElevated,
                borderRadius: BorderRadius.circular(20.0),
                border: Border.all(
                  color: state.isListening
                      ? ObsidianTheme.success.withOpacity(0.3)
                      : Colors.white.withOpacity(0.05),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: state.isListening ? ObsidianTheme.success : ObsidianTheme.outline,
                      shape: BoxShape.circle,
                      boxShadow: state.isListening
                          ? [
                              BoxShadow(
                                color: ObsidianTheme.success.withOpacity(0.6),
                                blurRadius: 8,
                                spreadRadius: 1,
                              )
                            ]
                          : [],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    state.isListening ? l10n.statusLive : "Afinador inactivo / inactiu",
                    style: GoogleFonts.jetBrainsMono(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: state.isListening ? ObsidianTheme.success : ObsidianTheme.outline,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            if (!state.hasPermission)
              // Permission Request Banner
              Container(
                padding: const EdgeInsets.all(20.0),
                decoration: BoxDecoration(
                  color: ObsidianTheme.surfaceElevated,
                  borderRadius: BorderRadius.circular(16.0),
                  border: Border.all(color: ObsidianTheme.warning.withOpacity(0.3)),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.mic_off_rounded,
                      color: ObsidianTheme.warning,
                      size: 48,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      "Se requiere acceso al micrófono para afinar / Es requereix micròfon",
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: ObsidianTheme.textOnSurface,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ObsidianTheme.primary,
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () => notifier.startListening(),
                      child: const Text("Permitir / Permetre"),
                    ),
                  ],
                ),
              )
            else ...[
              // Active Tuner Display Panel
              Container(
                padding: const EdgeInsets.all(20.0),
                decoration: BoxDecoration(
                  color: ObsidianTheme.surfaceElevated,
                  borderRadius: BorderRadius.circular(24.0),
                  border: Border.all(color: Colors.white.withOpacity(0.05)),
                  boxShadow: [
                    BoxShadow(
                      color: (state.isInTune ? ObsidianTheme.success : ObsidianTheme.primary)
                          .withOpacity(0.05),
                      blurRadius: 20,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    // Note Name & Octave
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          state.noteName,
                          style: GoogleFonts.inter(
                            fontSize: noteFontSize,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.04,
                            color: state.isInTune
                                ? ObsidianTheme.success
                                : ObsidianTheme.primaryLight,
                          ),
                        ),
                        if (state.octave > 0)
                          Text(
                            state.octave.toString(),
                            style: GoogleFonts.inter(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: state.isInTune ? ObsidianTheme.success : ObsidianTheme.primary,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    // Tuner needle visualizer
                    TunerNeedleGauge(
                      centDeviation: state.centDeviation,
                      isInTune: state.isInTune,
                    ),

                    // Cent Deviation labels
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "-50c",
                            style: GoogleFonts.jetBrainsMono(
                              fontSize: 12,
                              color: ObsidianTheme.outline,
                            ),
                          ),
                          Text(
                            state.isInTune
                                ? l10n.statusInTune
                                : state.detectedFrequency > 0
                                    ? "${state.centDeviation > 0 ? '+' : ''}${state.centDeviation.toStringAsFixed(1)}c"
                                    : "---",
                            style: GoogleFonts.jetBrainsMono(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: state.isInTune
                                  ? ObsidianTheme.success
                                  : ObsidianTheme.primaryLight,
                            ),
                          ),
                          Text(
                            "+50c",
                            style: GoogleFonts.jetBrainsMono(
                              fontSize: 12,
                              color: ObsidianTheme.outline,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // String detection and recommendation
              Container(
                padding: const EdgeInsets.all(14.0),
                decoration: BoxDecoration(
                  color: ObsidianTheme.surfaceElevated,
                  borderRadius: BorderRadius.circular(16.0),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Cuerda objetivo',
                      style: GoogleFonts.jetBrainsMono(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: ObsidianTheme.outline,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      state.guitarStringName ?? 'No detectada',
                      style: GoogleFonts.inter(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: ObsidianTheme.textOnSurface,
                      ),
                    ),
                    if (state.guitarStringTargetHz != null)
                      Text(
                        'Objetivo: ${state.guitarStringTargetHz!.toStringAsFixed(2)} Hz',
                        style: GoogleFonts.jetBrainsMono(
                          fontSize: 12,
                          color: ObsidianTheme.outline,
                        ),
                      ),
                    const SizedBox(height: 8),
                    Text(
                      state.guitarTuningHint,
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: state.guitarTuningHint == 'Afinada'
                            ? ObsidianTheme.success
                            : ObsidianTheme.primaryLight,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Control buttons grid (Hz, Reference, Mode)
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _buildStatusCard(
                    l10n.controlHz,
                    state.detectedFrequency > 0
                        ? "${state.detectedFrequency.toStringAsFixed(2)}"
                        : "0.00",
                    width: (constraints.maxWidth - 12) / 2,
                  ),
                  _buildStatusCard(
                    l10n.controlRef,
                    "${state.referencePitch.toInt()}Hz",
                    width: (constraints.maxWidth - 12) / 2,
                    onTap: () {
                      // Custom interactive adjustment: increment by 1Hz or reset to 440Hz
                      double nextRef = state.referencePitch + 1;
                      if (nextRef > 445) nextRef = 438;
                      notifier.setReferencePitch(nextRef);
                    },
                  ),
                  _buildStatusCard(
                    l10n.controlMode,
                    l10n.guitarMode.toUpperCase(),
                    width: constraints.maxWidth,
                  ),
                ],
              ),
              const SizedBox(height: 32),

              // Play / Pause Float Button
              Center(
                child: InkWell(
                  onTap: () {
                    if (state.isListening) {
                      notifier.stopListening();
                    } else {
                      notifier.startListening();
                    }
                  },
                  borderRadius: BorderRadius.circular(100),
                  child: Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: state.isListening ? Colors.red.withOpacity(0.2) : ObsidianTheme.primary.withOpacity(0.2),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: state.isListening ? Colors.red : ObsidianTheme.primary,
                        width: 2.0,
                      ),
                    ),
                    child: Icon(
                      state.isListening ? Icons.stop_rounded : Icons.mic_rounded,
                      color: state.isListening ? Colors.red : ObsidianTheme.primary,
                      size: 36,
                    ),
                  ),
                ),
              ),
            ],
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildStatusCard(String label, String value, {required double width, VoidCallback? onTap}) {
    return SizedBox(
      width: width,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16.0),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16.0),
          decoration: BoxDecoration(
            color: ObsidianTheme.surfaceElevated,
            borderRadius: BorderRadius.circular(16.0),
            border: Border.all(color: Colors.white.withOpacity(0.05)),
          ),
          child: Column(
            children: [
              Text(
                label.toUpperCase(),
                style: GoogleFonts.jetBrainsMono(
                  fontSize: 10,
                  color: ObsidianTheme.outline,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                value,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: ObsidianTheme.textOnSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
