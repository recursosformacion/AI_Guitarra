import 'dart:async';
import 'dart:math';
import 'dart:typed_data';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:record/record.dart';
import 'package:pitch_detector_dart/pitch_detector.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:virtuoso_tuner/features/tuner/utils/tuner_math.dart';

class TunerState {
  static const Object _unset = Object();

  final double detectedFrequency;
  final String noteName;
  final int octave;
  final double centDeviation;
  final double referencePitch;
  final bool isListening;
  final bool hasPermission;
  final String? guitarStringName;
  final double? guitarStringTargetHz;
  final double? guitarStringCentDeviation;
  final String guitarTuningHint;

  TunerState({
    required this.detectedFrequency,
    required this.noteName,
    required this.octave,
    required this.centDeviation,
    required this.referencePitch,
    required this.isListening,
    required this.hasPermission,
    required this.guitarStringName,
    required this.guitarStringTargetHz,
    required this.guitarStringCentDeviation,
    required this.guitarTuningHint,
  });

  TunerState copyWith({
    double? detectedFrequency,
    String? noteName,
    int? octave,
    double? centDeviation,
    double? referencePitch,
    bool? isListening,
    bool? hasPermission,
    Object? guitarStringName = _unset,
    Object? guitarStringTargetHz = _unset,
    Object? guitarStringCentDeviation = _unset,
    String? guitarTuningHint,
  }) {
    return TunerState(
      detectedFrequency: detectedFrequency ?? this.detectedFrequency,
      noteName: noteName ?? this.noteName,
      octave: octave ?? this.octave,
      centDeviation: centDeviation ?? this.centDeviation,
      referencePitch: referencePitch ?? this.referencePitch,
      isListening: isListening ?? this.isListening,
      hasPermission: hasPermission ?? this.hasPermission,
        guitarStringName: identical(guitarStringName, _unset)
          ? this.guitarStringName
          : guitarStringName as String?,
        guitarStringTargetHz: identical(guitarStringTargetHz, _unset)
          ? this.guitarStringTargetHz
          : guitarStringTargetHz as double?,
        guitarStringCentDeviation: identical(guitarStringCentDeviation, _unset)
          ? this.guitarStringCentDeviation
          : guitarStringCentDeviation as double?,
      guitarTuningHint: guitarTuningHint ?? this.guitarTuningHint,
    );
  }

  bool get isInTune => detectedFrequency > 0 && centDeviation.abs() < 4.0;
}

class TunerNotifier extends StateNotifier<TunerState> {
  final AudioRecorder _recorder = AudioRecorder();
  late final PitchDetector _pitchDetector;
  StreamSubscription? _audioSubscription;
  bool _isProcessingFrame = false;
  final BytesBuilder _pcmAccumulator = BytesBuilder(copy: false);
  final List<double> _pitchHistory = <double>[];
  int _missedFrames = 0;
  static const int sampleRate = 44100;
  static const int bufferSize = 2048;
  // Standard Guitar (E2-E4)
  static const List<_InstrumentString> _guitarStandard = [
    _InstrumentString(name: '6ª (Mi2)', frequency: 82.41, instrument: 'Guitarra'),
    _InstrumentString(name: '5ª (La2)', frequency: 110.00, instrument: 'Guitarra'),
    _InstrumentString(name: '4ª (Re3)', frequency: 146.83, instrument: 'Guitarra'),
    _InstrumentString(name: '3ª (Sol3)', frequency: 196.00, instrument: 'Guitarra'),
    _InstrumentString(name: '2ª (Si3)', frequency: 246.94, instrument: 'Guitarra'),
    _InstrumentString(name: '1ª (Mi4)', frequency: 329.63, instrument: 'Guitarra'),
  ];

  // Ukulele (G4-C4-E4-A4) - Soprano/Concert/Tenor tuning
  static const List<_InstrumentString> _ukuleleStandard = [
    _InstrumentString(name: '4ª (Sol4)', frequency: 392.00, instrument: 'Ukulele'),
    _InstrumentString(name: '3ª (Do4)', frequency: 261.63, instrument: 'Ukulele'),
    _InstrumentString(name: '2ª (Mi4)', frequency: 329.63, instrument: 'Ukulele'),
    _InstrumentString(name: '1ª (La4)', frequency: 440.00, instrument: 'Ukulele'),
  ];

  // Violin (G3-D4-A4-E5)
  static const List<_InstrumentString> _violinStandard = [
    _InstrumentString(name: '4ª (Sol3)', frequency: 196.00, instrument: 'Violín'),
    _InstrumentString(name: '3ª (Re4)', frequency: 293.66, instrument: 'Violín'),
    _InstrumentString(name: '2ª (La4)', frequency: 440.00, instrument: 'Violín'),
    _InstrumentString(name: '1ª (Mi5)', frequency: 659.25, instrument: 'Violín'),
  ];

  // Bass Guitar (E1-A1-D2-G2) - 4 string standard
  static const List<_InstrumentString> _bassStandard = [
    _InstrumentString(name: '4ª (Mi1)', frequency: 41.20, instrument: 'Bajo'),
    _InstrumentString(name: '3ª (La1)', frequency: 55.00, instrument: 'Bajo'),
    _InstrumentString(name: '2ª (Re2)', frequency: 73.42, instrument: 'Bajo'),
    _InstrumentString(name: '1ª (Sol2)', frequency: 98.00, instrument: 'Bajo'),
  ];

  // Cello (C2-G2-D3-A3)
  static const List<_InstrumentString> _celloStandard = [
    _InstrumentString(name: '4ª (Do2)', frequency: 65.41, instrument: 'Violonchelo'),
    _InstrumentString(name: '3ª (Sol2)', frequency: 98.00, instrument: 'Violonchelo'),
    _InstrumentString(name: '2ª (Re3)', frequency: 146.83, instrument: 'Violonchelo'),
    _InstrumentString(name: '1ª (La3)', frequency: 220.00, instrument: 'Violonchelo'),
  ];

  static const List<_InstrumentString> _standardStrings = _guitarStandard;
  static const double _maxStringDetectionCents = 180.0;
  static const double _inTuneCents = 4.0;
  static const double _minRms = 0.007;
  static const double _minValidHz = 70.0;
  static const double _maxValidHz = 360.0;
  static const double _minProbability = 0.25;

  TunerNotifier()
      : super(TunerState(
          detectedFrequency: 0.0,
          noteName: '-',
          octave: 0,
          centDeviation: 0.0,
          referencePitch: 440.0,
          isListening: false,
          hasPermission: false,
          guitarStringName: null,
          guitarStringTargetHz: null,
          guitarStringCentDeviation: null,
          guitarTuningHint: 'Escucha una cuerda al aire',
        )) {
    _pitchDetector = PitchDetector(
      audioSampleRate: sampleRate.toDouble(),
      bufferSize: bufferSize,
    );
  }

  Future<void> checkPermission() async {
    final status = await Permission.microphone.status;
    state = state.copyWith(hasPermission: status.isGranted);
  }

  Future<void> startListening() async {
    if (state.isListening) return;

    final permissionStatus = await Permission.microphone.request();
    final hasMicPermission = permissionStatus.isGranted;
    state = state.copyWith(hasPermission: hasMicPermission);

    if (!hasMicPermission) {
      state = state.copyWith(guitarTuningHint: 'Sin permiso de micrófono');
      return;
    }

    final recorderPermission = await _recorder.hasPermission();
    if (!recorderPermission) {
      state = state.copyWith(
        hasPermission: false,
        guitarTuningHint: 'Permiso de micrófono denegado',
      );
      return;
    }

    try {
      final stream = await _recorder.startStream(const RecordConfig(
        encoder: AudioEncoder.pcm16bits,
        sampleRate: sampleRate,
        numChannels: 1,
      ));

      _pcmAccumulator.clear();
      _pitchHistory.clear();
      _missedFrames = 0;

      state = state.copyWith(isListening: true);

      _audioSubscription = stream.listen(
        (data) {
          unawaited(_processAudioFrame(data));
        },
        onError: (Object error) {
          state = state.copyWith(
            isListening: false,
            guitarTuningHint: 'Error de captura de audio',
          );
        },
        cancelOnError: false,
      );
    } catch (e) {
      state = state.copyWith(guitarTuningHint: 'Error al iniciar micrófono');
      state = state.copyWith(isListening: false);
    }
  }

  Future<void> _processAudioFrame(Uint8List data) async {
    _pcmAccumulator.add(data);

    final requiredBytes = bufferSize * 2;
    final available = _pcmAccumulator.length;
    if (_isProcessingFrame || available < requiredBytes) return;

    final aggregate = _pcmAccumulator.takeBytes();
    if (aggregate.length > requiredBytes) {
      _pcmAccumulator.add(aggregate.sublist(requiredBytes));
    }
    final frame = Uint8List.sublistView(aggregate, 0, requiredBytes);
    final pcm = Int16List.view(frame.buffer, frame.offsetInBytes, bufferSize);

    _isProcessingFrame = true;
    try {
      final rms = _computeRms(pcm);
      if (rms < _minRms) {
        _handleNoReliablePitch();
        return;
      }

      final result = await _pitchDetector.getPitchFromIntBuffer(frame);

      final rawPitch = result.pitch;
      final hasReliablePitch =
          result.pitched &&
          result.probability >= _minProbability &&
          rawPitch >= _minValidHz &&
          rawPitch <= _maxValidHz;

      if (hasReliablePitch) {
        final stablePitch = _smoothPitch(rawPitch);
        final mapped = TunerMath.findNote(
          stablePitch,
          refA4: state.referencePitch,
        );

        final detection = _detectClosestGuitarString(stablePitch);

        state = state.copyWith(
          detectedFrequency: mapped.frequency,
          noteName: mapped.noteName,
          octave: mapped.octave,
          centDeviation: mapped.centDeviation,
          guitarStringName: detection?.stringName,
          guitarStringTargetHz: detection?.targetFrequency,
          guitarStringCentDeviation: detection?.centsOff,
          guitarTuningHint: _buildTuningHint(detection),
        );
        _missedFrames = 0;
      } else {
        _handleNoReliablePitch();
      }
    } catch (_) {
      // Ignore noisy/invalid chunks and keep listening.
      _handleNoReliablePitch();
    } finally {
      _isProcessingFrame = false;
    }
  }

  double _computeRms(Int16List pcm) {
    if (pcm.isEmpty) return 0.0;
    var sumSquares = 0.0;
    for (final sample in pcm) {
      final normalized = sample / 32768.0;
      sumSquares += normalized * normalized;
    }
    return sqrt(sumSquares / pcm.length);
  }

  double _smoothPitch(double pitch) {
    _pitchHistory.add(pitch);
    if (_pitchHistory.length > 5) {
      _pitchHistory.removeAt(0);
    }

    final sorted = List<double>.from(_pitchHistory)..sort();
    return sorted[sorted.length ~/ 2];
  }

  void _handleNoReliablePitch() {
    _missedFrames += 1;
    if (_missedFrames < 3) return;

    _pitchHistory.clear();
    state = state.copyWith(
      detectedFrequency: 0.0,
      noteName: '-',
      octave: 0,
      centDeviation: 0.0,
      guitarStringName: null,
      guitarStringTargetHz: null,
      guitarStringCentDeviation: null,
      guitarTuningHint: 'Escucha una cuerda al aire',
    );
  }

  _StringDetection? _detectClosestGuitarString(double detectedHz) {
    _StringDetection? bestMatch;

    for (final string in _standardStrings) {
      final centsOff = 1200 * (log(detectedHz / string.frequency) / ln2);
      final absCents = centsOff.abs();

      if (bestMatch == null || absCents < bestMatch.centsOff.abs()) {
        bestMatch = _StringDetection(
          stringName: string.name,
          targetFrequency: string.frequency,
          centsOff: centsOff,
        );
      }
    }

    if (bestMatch == null || bestMatch.centsOff.abs() > _maxStringDetectionCents) {
      return null;
    }

    return bestMatch;
  }

  String _buildTuningHint(_StringDetection? detection) {
    if (detection == null) {
      return 'No coincide con cuerda estándar';
    }

    final cents = detection.centsOff;
    if (cents.abs() <= _inTuneCents) {
      return 'Afinada';
    }
    if (cents < 0) {
      return 'Subir tensión (apretar clavija)';
    }
    return 'Bajar tensión (aflojar clavija)';
  }

  Future<void> stopListening() async {
    if (!state.isListening) return;

    await _audioSubscription?.cancel();
    _audioSubscription = null;
    await _recorder.stop();
    _pcmAccumulator.clear();
    _pitchHistory.clear();
    _missedFrames = 0;

    state = state.copyWith(
      isListening: false,
      detectedFrequency: 0.0,
      noteName: '-',
      octave: 0,
      centDeviation: 0.0,
      guitarStringName: null,
      guitarStringTargetHz: null,
      guitarStringCentDeviation: null,
      guitarTuningHint: 'Escucha una cuerda al aire',
    );
  }

  void setReferencePitch(double ref) {
    state = state.copyWith(referencePitch: ref.clamp(400.0, 480.0));
  }

  @override
  void dispose() {
    _audioSubscription?.cancel();
    _recorder.dispose();
    super.dispose();
  }
}

final tunerProvider = StateNotifierProvider<TunerNotifier, TunerState>((ref) {
  return TunerNotifier();
});

class _InstrumentString {
  final String name;
  final double frequency;
  final String instrument;

  const _InstrumentString({
    required this.name,
    required this.frequency,
    required this.instrument,
  });
}

class _StringDetection {
  final String stringName;
  final double targetFrequency;
  final double centsOff;

  const _StringDetection({
    required this.stringName,
    required this.targetFrequency,
    required this.centsOff,
  });
}
