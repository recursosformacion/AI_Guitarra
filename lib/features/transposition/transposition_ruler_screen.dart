import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:virtuoso_tuner/core/localization/app_localizations.dart';
import 'package:virtuoso_tuner/core/theme.dart';
import 'package:virtuoso_tuner/features/transposition/transposition_provider.dart';
import 'package:virtuoso_tuner/features/transposition/widgets/horizontal_ruler.dart';

class TranspositionRulerScreen extends ConsumerWidget {
  const TranspositionRulerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(transpositionProvider);
    final notifier = ref.read(transpositionProvider.notifier);
    final l10n = AppLocalizations.of(context)!;

    const notes = TranspositionNotifier.notes;

    final originalNoteName = notes[state.originalNoteIndex];
    final targetNoteName = notes[state.targetNoteIndex];

    final offsetText = state.semitonesOffset == 0
        ? "0"
        : "${state.semitonesOffset > 0 ? '+' : ''}${state.semitonesOffset}";

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.rulerTitle,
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
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Capo Glassmorphic Control
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
              decoration: BoxDecoration(
                color: ObsidianTheme.surfaceElevated,
                borderRadius: BorderRadius.circular(16.0),
                border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.rulerCapo(state.capo.toString()),
                    style: GoogleFonts.jetBrainsMono(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: ObsidianTheme.primaryLight,
                    ),
                  ),
                  Row(
                    children: [
                      IconButton(
                        onPressed: state.capo > 0 ? notifier.decrementCapo : null,
                        icon: const Icon(Icons.remove),
                        color: ObsidianTheme.textOnSurface,
                        disabledColor: ObsidianTheme.outlineVariant,
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        onPressed: state.capo < 12 ? notifier.incrementCapo : null,
                        icon: const Icon(Icons.add),
                        color: ObsidianTheme.textOnSurface,
                        disabledColor: ObsidianTheme.outlineVariant,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Ruler 1: Original Key (Electric Blue)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 4.0, bottom: 8.0),
                  child: Text(
                    l10n.originalKey,
                    style: GoogleFonts.jetBrainsMono(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: ObsidianTheme.outline,
                    ),
                  ),
                ),
                HorizontalRuler(
                  selectedIndex: state.originalNoteIndex,
                  onNoteChanged: notifier.setOriginalNote,
                  activeColor: ObsidianTheme.primary,
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Ruler 2: Target Key (Neon Green)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 4.0, bottom: 8.0),
                  child: Text(
                    l10n.targetKey,
                    style: GoogleFonts.jetBrainsMono(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: ObsidianTheme.outline,
                    ),
                  ),
                ),
                HorizontalRuler(
                  selectedIndex: state.targetNoteIndex,
                  onNoteChanged: notifier.setTargetNote,
                  activeColor: ObsidianTheme.success,
                ),
              ],
            ),
            const SizedBox(height: 32),

            // Key details result cards
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16.0),
                    decoration: BoxDecoration(
                      color: ObsidianTheme.surfaceElevated,
                      borderRadius: BorderRadius.circular(16.0),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.originalKey,
                          style: GoogleFonts.jetBrainsMono(
                            fontSize: 10,
                            color: ObsidianTheme.outline,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "$originalNoteName Major",
                          style: GoogleFonts.inter(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: ObsidianTheme.textOnSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12.0),
                  child: Icon(
                    Icons.arrow_forward_rounded,
                    color: ObsidianTheme.primary,
                    size: 28,
                  ),
                ),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16.0),
                    decoration: BoxDecoration(
                      color: ObsidianTheme.surfaceElevated,
                      borderRadius: BorderRadius.circular(16.0),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.targetKey,
                          style: GoogleFonts.jetBrainsMono(
                            fontSize: 10,
                            color: ObsidianTheme.outline,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "$targetNoteName Major",
                          style: GoogleFonts.inter(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: ObsidianTheme.success,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),

            // Semitone offset summary banner
            Container(
              padding: const EdgeInsets.symmetric(vertical: 20.0),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    ObsidianTheme.primary.withValues(alpha: 0.15),
                    ObsidianTheme.success.withValues(alpha: 0.05),
                  ],
                ),
                borderRadius: BorderRadius.circular(16.0),
                border: Border.all(
                  color: ObsidianTheme.primary.withValues(alpha: 0.25),
                  width: 1.0,
                ),
              ),
              child: Column(
                children: [
                  Text(
                    offsetText,
                    style: GoogleFonts.inter(
                      fontSize: 48,
                      fontWeight: FontWeight.w900,
                      color: ObsidianTheme.textOnSurface,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "SEMITONOS / SEMITONS",
                    style: GoogleFonts.jetBrainsMono(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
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
