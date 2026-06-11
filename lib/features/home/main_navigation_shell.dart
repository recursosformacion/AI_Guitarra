import 'package:flutter/material.dart';
import 'package:virtuoso_tuner/core/localization/app_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:virtuoso_tuner/core/theme.dart';
import 'package:virtuoso_tuner/features/home/dashboard_screen.dart';
import 'package:virtuoso_tuner/features/tuner/tuner_screen.dart';
import 'package:virtuoso_tuner/features/pitch_pipe/pitch_pipe_screen.dart';
import 'package:virtuoso_tuner/features/transposition/transposition_ruler_screen.dart';
import 'package:virtuoso_tuner/features/score/score_reader_screen.dart';
import 'package:virtuoso_tuner/features/settings/settings_screen.dart';
import 'package:virtuoso_tuner/features/metronome/metronome_screen.dart';
import 'package:virtuoso_tuner/features/training/training_screen.dart';

class MainNavigationShell extends StatefulWidget {
  const MainNavigationShell({super.key});

  @override
  State<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends State<MainNavigationShell> {
  int _currentIndex = 0;

  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      DashboardScreen(onNavigateToTab: (index) {
        setState(() => _currentIndex = index);
      }),
      const TunerScreen(),
      const PitchPipeScreen(),
      const TranspositionRulerScreen(),
      const ScoreReaderScreen(),
      const MetronomeScreen(),
      const TrainingScreen(),
      const SettingsScreen(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      drawer: Drawer(
        backgroundColor: ObsidianTheme.surfaceElevated,
        child: Column(
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(
                color: ObsidianTheme.background,
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.music_note_rounded,
                      size: 48,
                      color: ObsidianTheme.primary,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.appName,
                      style: GoogleFonts.inter(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: ObsidianTheme.textOnSurface,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            _buildDrawerItem(0, Icons.dashboard_rounded, l10n.navHome),
            _buildDrawerItem(1, Icons.tune_rounded, l10n.navTuner),
            _buildDrawerItem(2, Icons.audiotrack_rounded, l10n.pitchPipeTitle),
            _buildDrawerItem(3, Icons.straighten_rounded, l10n.rulerTitle),
            _buildDrawerItem(4, Icons.library_music_rounded, l10n.scoreTitle),
            _buildDrawerItem(5, Icons.av_timer_rounded, l10n.navMetronome),
            _buildDrawerItem(6, Icons.fitness_center_rounded, l10n.navTraining),
            _buildDrawerItem(7, Icons.settings_rounded, l10n.navSettings),
          ],
        ),
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: ObsidianTheme.surfaceElevated,
          border: const Border(
            top: BorderSide(color: Color(0xFF2A2A2A), width: 1.0),
          ),
        ),
        child: SafeArea(
          top: false,
          child: BottomNavigationBar(
            currentIndex: _currentIndex,
            onTap: (index) {
              setState(() => _currentIndex = index);
            },
            backgroundColor: Colors.transparent,
            selectedItemColor: ObsidianTheme.primaryLight,
            unselectedItemColor: ObsidianTheme.outline,
            selectedLabelStyle: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.bold),
            unselectedLabelStyle: GoogleFonts.inter(fontSize: 10),
            type: BottomNavigationBarType.fixed,
            elevation: 0,
            items: [
              BottomNavigationBarItem(
                icon: const Icon(Icons.home_rounded),
                activeIcon: const Icon(Icons.home_rounded, color: ObsidianTheme.primary),
                label: l10n.navHome,
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.tune_outlined),
                activeIcon: const Icon(Icons.tune_rounded, color: ObsidianTheme.primary),
                label: l10n.navTuner,
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.music_note_outlined),
                activeIcon: const Icon(Icons.music_note_rounded, color: ObsidianTheme.primary),
                label: l10n.navPitchPipe,
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.straighten_outlined),
                activeIcon: const Icon(Icons.straighten_rounded, color: ObsidianTheme.primary),
                label: l10n.navRuler,
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.library_music_outlined),
                activeIcon: const Icon(Icons.library_music_rounded, color: ObsidianTheme.primary),
                label: l10n.navScore,
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.av_timer_outlined),
                activeIcon: const Icon(Icons.av_timer_rounded, color: ObsidianTheme.primary),
                label: l10n.quickAccessMetronome,
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.fitness_center_outlined),
                activeIcon: const Icon(Icons.fitness_center_rounded, color: ObsidianTheme.primary),
                label: l10n.quickAccessTraining,
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.settings_outlined),
                activeIcon: const Icon(Icons.settings_rounded, color: ObsidianTheme.primary),
                label: l10n.navSettings,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDrawerItem(int index, IconData icon, String label) {
    final isSelected = _currentIndex == index;
    return ListTile(
      leading: Icon(
        icon,
        color: isSelected ? ObsidianTheme.primary : ObsidianTheme.outline,
      ),
      title: Text(
        label,
        style: GoogleFonts.inter(
          color: isSelected ? ObsidianTheme.primaryLight : ObsidianTheme.textOnSurface,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      selected: isSelected,
      onTap: () {
        setState(() => _currentIndex = index);
        Navigator.pop(context); // Close drawer
      },
    );
  }
}
