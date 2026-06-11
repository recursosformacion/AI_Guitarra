import 'package:flutter_riverpod/flutter_riverpod.dart';

class TranspositionState {
  final int originalNoteIndex;
  final int targetNoteIndex;
  final int capo;

  TranspositionState({
    required this.originalNoteIndex,
    required this.targetNoteIndex,
    required this.capo,
  });

  TranspositionState copyWith({
    int? originalNoteIndex,
    int? targetNoteIndex,
    int? capo,
  }) {
    return TranspositionState(
      originalNoteIndex: originalNoteIndex ?? this.originalNoteIndex,
      targetNoteIndex: targetNoteIndex ?? this.targetNoteIndex,
      capo: capo ?? this.capo,
    );
  }

  int get semitonesOffset {
    int diff = targetNoteIndex - originalNoteIndex;
    int offset = (diff - capo) % 12;
    if (offset < 0) offset += 12;
    return offset;
  }
}

class TranspositionNotifier extends StateNotifier<TranspositionState> {
  TranspositionNotifier()
      : super(TranspositionState(
          originalNoteIndex: 4, // Default to 'Mi' (E)
          targetNoteIndex: 7, // Default to 'Sol' (G)
          capo: 0,
        ));

  static const List<String> notes = [
    'Do',
    'Do#',
    'Re',
    'Re#',
    'Mi',
    'Fa',
    'Fa#',
    'Sol',
    'Sol#',
    'La',
    'La#',
    'Si',
  ];

  static const List<String> noteModes = [
    'Major',
    'Minor',
  ];

  void setOriginalNote(int index) {
    state = state.copyWith(originalNoteIndex: index % 12);
  }

  void setTargetNote(int index) {
    state = state.copyWith(targetNoteIndex: index % 12);
  }

  void setCapo(int capo) {
    state = state.copyWith(capo: capo.clamp(0, 12));
  }

  void incrementCapo() {
    state = state.copyWith(capo: (state.capo + 1).clamp(0, 12));
  }

  void decrementCapo() {
    state = state.copyWith(capo: (state.capo - 1).clamp(0, 12));
  }
}

final transpositionProvider =
    StateNotifierProvider<TranspositionNotifier, TranspositionState>((ref) {
  return TranspositionNotifier();
});
