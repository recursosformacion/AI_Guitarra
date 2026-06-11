import 'dart:math';

class NoteUtils {
  static const List<String> chromaticNames = [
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

  static const List<double> chromaticFrequenciesC4 = [
    261.63,
    277.18,
    293.66,
    311.13,
    329.63,
    349.23,
    369.99,
    392.00,
    415.30,
    440.00,
    466.16,
    493.88,
  ];

  static List<double> majorScaleFrom(int rootIndex, {int octaveShift = 0}) {
    const intervals = [0, 2, 4, 5, 7, 9, 11, 12];
    final baseRoot = chromaticFrequenciesC4[rootIndex % 12];
    final octaveMultiplier = pow(2.0, octaveShift).toDouble();

    return intervals
        .map((semitones) => baseRoot * octaveMultiplier * pow(2.0, semitones / 12.0).toDouble())
        .toList();
  }
}
