import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:typed_data';
import 'package:virtuoso_tuner/core/audio/tone_engine.dart';

class SettingsState {
  final Locale locale;
  final double referencePitch;
  final String temperament;
  final String connectedDeviceName;
  final int latencyMs;
  final ToneBackend audioBackend;
  final bool midiReady;
  final int midiProgram;
  final bool midiLoading;
  final String? soundfontLabel;
  final String? audioStatusMessage;

  SettingsState({
    required this.locale,
    required this.referencePitch,
    required this.temperament,
    required this.connectedDeviceName,
    required this.latencyMs,
    required this.audioBackend,
    required this.midiReady,
    required this.midiProgram,
    required this.midiLoading,
    required this.soundfontLabel,
    required this.audioStatusMessage,
  });

  SettingsState copyWith({
    Locale? locale,
    double? referencePitch,
    String? temperament,
    String? connectedDeviceName,
    int? latencyMs,
    ToneBackend? audioBackend,
    bool? midiReady,
    int? midiProgram,
    bool? midiLoading,
    Object? soundfontLabel = _unset,
    Object? audioStatusMessage = _unset,
  }) {
    return SettingsState(
      locale: locale ?? this.locale,
      referencePitch: referencePitch ?? this.referencePitch,
      temperament: temperament ?? this.temperament,
      connectedDeviceName: connectedDeviceName ?? this.connectedDeviceName,
      latencyMs: latencyMs ?? this.latencyMs,
      audioBackend: audioBackend ?? this.audioBackend,
      midiReady: midiReady ?? this.midiReady,
      midiProgram: midiProgram ?? this.midiProgram,
      midiLoading: midiLoading ?? this.midiLoading,
      soundfontLabel: identical(soundfontLabel, _unset)
          ? this.soundfontLabel
          : soundfontLabel as String?,
      audioStatusMessage: identical(audioStatusMessage, _unset)
          ? this.audioStatusMessage
          : audioStatusMessage as String?,
    );
  }

  static const Object _unset = Object();
}

class SettingsNotifier extends StateNotifier<SettingsState> {
  final ToneEngine _toneEngine = ToneEngine.instance;

  SettingsNotifier()
      : super(SettingsState(
          locale: const Locale('ca'), // Default to Catalan (per Screen 5 config)
          referencePitch: 440.0,
          temperament: "Igual / Equal",
          connectedDeviceName: "BT_PEDAL_X1",
          latencyMs: 2,
          audioBackend: ToneBackend.synth,
          midiReady: false,
          midiProgram: 0,
          midiLoading: false,
          soundfontLabel: null,
          audioStatusMessage: null,
        ));

  void setLocale(Locale newLocale) {
    state = state.copyWith(locale: newLocale);
  }

  void setReferencePitch(double pitch) {
    state = state.copyWith(referencePitch: pitch.clamp(400.0, 480.0));
  }

  void setTemperament(String temperament) {
    state = state.copyWith(temperament: temperament);
  }

  void setLatency(int latency) {
    state = state.copyWith(latencyMs: latency.clamp(1, 100));
  }

  Future<void> setAudioBackend(ToneBackend backend) async {
    if (backend == ToneBackend.midi && !state.midiReady) {
      state = state.copyWith(
        audioStatusMessage: 'Carga primero un archivo .sf2',
      );
      return;
    }

    _toneEngine.setBackend(backend);
    state = state.copyWith(audioBackend: backend, audioStatusMessage: null);
  }

  Future<void> setMidiProgram(int program) async {
    final clamped = program.clamp(0, 127);
    if (state.midiReady) {
      await _toneEngine.selectMidiProgram(clamped);
    }
    state = state.copyWith(midiProgram: clamped);
  }

  Future<void> loadSoundfont({String? filePath, Uint8List? bytes, String? label}) async {
    state = state.copyWith(midiLoading: true, audioStatusMessage: null);

    try {
      bool ok = false;
      if (bytes != null && bytes.isNotEmpty) {
        ok = await _toneEngine.loadMidiSoundfontFromBytes(bytes);
      } else if (filePath != null && filePath.isNotEmpty) {
        ok = await _toneEngine.loadMidiSoundfontFromFile(filePath);
      }

      if (!ok) {
        state = state.copyWith(
          midiLoading: false,
          midiReady: false,
          audioStatusMessage:
              'No se pudo cargar el .sf2. En Android revisa CMake 3.22.1 y prueba otro SoundFont.',
        );
        return;
      }

      await _toneEngine.selectMidiProgram(state.midiProgram);
      _toneEngine.setBackend(ToneBackend.midi);
      state = state.copyWith(
        midiLoading: false,
        midiReady: true,
        audioBackend: ToneBackend.midi,
        soundfontLabel: label,
        audioStatusMessage: 'SoundFont cargado correctamente',
      );
    } catch (_) {
      state = state.copyWith(
        midiLoading: false,
        midiReady: false,
        audioStatusMessage:
            'Error cargando .sf2. Intenta otro archivo o vuelve al modo Synth.',
      );
    }
  }
}

final settingsProvider =
    StateNotifierProvider<SettingsNotifier, SettingsState>((ref) {
  return SettingsNotifier();
});
