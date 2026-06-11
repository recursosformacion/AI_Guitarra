import 'dart:math';

class TunerResult {
  final String noteName;
  final int octave;
  final double centDeviation; // -50 to +50 cents
  final double frequency;

  TunerResult({
    required this.noteName,
    required this.octave,
    required this.centDeviation,
    required this.frequency,
  });
}

class TunerMath {
  static const List<String> notesSolfege = [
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

  static const List<String> notesEnglish = [
    'C',
    'C#',
    'D',
    'D#',
    'E',
    'F',
    'F#',
    'G',
    'G#',
    'A',
    'A#',
    'B',
  ];

  /// Calculates closest note, octave, and cents deviation for a given frequency.
  /// Uses reference frequency [refA4] (default 440 Hz).
  static TunerResult findNote(double frequency, {double refA4 = 440.0}) {
    if (frequency <= 0) {
      return TunerResult(
        noteName: '-',
        octave: 0,
        centDeviation: 0.0,
        frequency: 0.0,
      );
    }

    // Calculate MIDI pitch: p = 69 + 12 * log2(f / refA4)
    final double log2FrequencyRatio = log(frequency / refA4) / log(2);
    final double midiDouble = 69 + 12 * log2FrequencyRatio;
    final int midiInt = midiDouble.round();

    // Mapping midi to chromatic index (0-11, where 0 is C / Do)
    // MIDI 60 is C4 (Do4). MIDI 0 is C-1.
    final int noteIndex = (midiInt % 12);
    final int octave = (midiInt ~/ 12) - 1;

    final double centDeviation = (midiDouble - midiInt) * 100;

    return TunerResult(
      noteName: notesSolfege[noteIndex],
      octave: octave,
      centDeviation: centDeviation.clamp(-50.0, 50.0),
      frequency: frequency,
    );
  }

  /// Calculates frequency for a specific note and octave.
  static double frequencyForNote(int noteIndex, int octave, {double refA4 = 440.0}) {
    final int midiNote = (octave + 1) * 12 + noteIndex;
    return refA4 * pow(2, (midiNote - 69) / 12.0);
  }
}
