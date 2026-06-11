import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ScoreState {
  final String? pdfPath;
  final bool isPdfLoading;
  final int selectedVoiceIndex; // 0: Soprano, 1: Alto, 2: Tenor, 3: Bajo
  final bool isPlaying;
  final double playbackProgress; // 0.0 to 1.0
  final int currentMeasure;

  ScoreState({
    this.pdfPath,
    required this.isPdfLoading,
    required this.selectedVoiceIndex,
    required this.isPlaying,
    required this.playbackProgress,
    required this.currentMeasure,
  });

  ScoreState copyWith({
    String? pdfPath,
    bool? isPdfLoading,
    int? selectedVoiceIndex,
    bool? isPlaying,
    double? playbackProgress,
    int? currentMeasure,
  }) {
    return ScoreState(
      pdfPath: pdfPath ?? this.pdfPath,
      isPdfLoading: isPdfLoading ?? this.isPdfLoading,
      selectedVoiceIndex: selectedVoiceIndex ?? this.selectedVoiceIndex,
      isPlaying: isPlaying ?? this.isPlaying,
      playbackProgress: playbackProgress ?? this.playbackProgress,
      currentMeasure: currentMeasure ?? this.currentMeasure,
    );
  }
}

class ScoreNotifier extends StateNotifier<ScoreState> {
  Timer? _playbackTimer;

  ScoreNotifier()
      : super(ScoreState(
          pdfPath: null,
          isPdfLoading: false,
          selectedVoiceIndex: 0, // Soprano
          isPlaying: false,
          playbackProgress: 0.0,
          currentMeasure: 1,
        ));

  void selectVoice(int index) {
    state = state.copyWith(selectedVoiceIndex: index.clamp(0, 3));
  }

  void setPdfPath(String? path) {
    state = state.copyWith(pdfPath: path, isPdfLoading: false);
  }

  void startLoadingPdf() {
    state = state.copyWith(isPdfLoading: true);
  }

  void togglePlayback() {
    if (state.isPlaying) {
      stopPlayback();
    } else {
      startPlayback();
    }
  }

  void startPlayback() {
    state = state.copyWith(isPlaying: true);
    _playbackTimer?.cancel();
    
    _playbackTimer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      double nextProgress = state.playbackProgress + 0.01;
      if (nextProgress >= 1.0) {
        nextProgress = 0.0;
      }
      
      final int currentMeasure = (nextProgress * 16).toInt() + 1; // 16 measures total

      state = state.copyWith(
        playbackProgress: nextProgress,
        currentMeasure: currentMeasure,
      );
    });
  }

  void stopPlayback() {
    _playbackTimer?.cancel();
    _playbackTimer = null;
    state = state.copyWith(isPlaying: false);
  }

  void resetPlayback() {
    stopPlayback();
    state = state.copyWith(playbackProgress: 0.0, currentMeasure: 1);
  }

  @override
  void dispose() {
    _playbackTimer?.cancel();
    super.dispose();
  }
}

final scoreProvider = StateNotifierProvider<ScoreNotifier, ScoreState>((ref) {
  return ScoreNotifier();
});
