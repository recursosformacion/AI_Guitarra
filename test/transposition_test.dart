import 'package:flutter_test/flutter_test.dart';
import 'package:virtuoso_tuner/features/transposition/transposition_provider.dart';

void main() {
  group('Transposition Calculation Tests', () {
    test('Identical keys should have 0 offset', () {
      final state = TranspositionState(
        originalNoteIndex: 0, // Do
        targetNoteIndex: 0, // Do
        capo: 0,
      );
      expect(state.semitonesOffset, 0);
    });

    test('Transposing from Do to Re should be +2 semitones', () {
      final state = TranspositionState(
        originalNoteIndex: 0, // Do
        targetNoteIndex: 2, // Re
        capo: 0,
      );
      expect(state.semitonesOffset, 2);
    });

    test('Transposing with capo should offset calculation', () {
      final state = TranspositionState(
        originalNoteIndex: 0, // Do
        targetNoteIndex: 2, // Re
        capo: 2, // Capo on fret 2
      );
      // target (2) - original (0) - capo (2) = 0 offset
      expect(state.semitonesOffset, 0);
    });

    test('Negative offsets should wrap around (modulo 12)', () {
      final state = TranspositionState(
        originalNoteIndex: 2, // Re
        targetNoteIndex: 0, // Do
        capo: 0,
      );
      // target (0) - original (2) = -2 => 10 semitones
      expect(state.semitonesOffset, 10);
    });
  });
}
