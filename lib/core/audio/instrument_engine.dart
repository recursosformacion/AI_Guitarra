import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter_midi_pro/flutter_midi_pro.dart';

class InstrumentEngine {
  InstrumentEngine._();

  static final InstrumentEngine instance = InstrumentEngine._();

  final MidiPro _midi = MidiPro();
  int? _soundfontId;
  int? _activeKey;

  bool get isReady => _soundfontId != null;

  Future<bool> loadSoundfontFile(String filePath, {int bank = 0, int program = 0}) async {
    try {
      if (_soundfontId != null) {
        await stop();
        await _midi.unloadSoundfont(_soundfontId!);
      }

      final sfId = await _midi.loadSoundfontFile(
        filePath: filePath,
        bank: bank,
        program: program,
      );

      _soundfontId = sfId;
      await _midi.selectInstrument(sfId: sfId, channel: 0, bank: bank, program: program);
      return true;
    } catch (e) {
      debugPrint('InstrumentEngine loadSoundfontFile error: $e');
      _soundfontId = null;
      return false;
    }
  }

  Future<bool> loadSoundfontBytes(Uint8List data, {int bank = 0, int program = 0}) async {
    try {
      if (_soundfontId != null) {
        await stop();
        await _midi.unloadSoundfont(_soundfontId!);
      }

      final sfId = await _midi.loadSoundfontData(
        data: data,
        bank: bank,
        program: program,
      );

      _soundfontId = sfId;
      await _midi.selectInstrument(sfId: sfId, channel: 0, bank: bank, program: program);
      return true;
    } catch (e) {
      debugPrint('InstrumentEngine loadSoundfontBytes error: $e');
      _soundfontId = null;
      return false;
    }
  }

  Future<bool> selectInstrument({required int program, int bank = 0}) async {
    final sfId = _soundfontId;
    if (sfId == null) return false;

    try {
      await _midi.selectInstrument(sfId: sfId, channel: 0, bank: bank, program: program);
      return true;
    } catch (e) {
      debugPrint('InstrumentEngine selectInstrument error: $e');
      return false;
    }
  }

  Future<void> playFrequencyContinuous(double frequency, {double volume = 0.8}) async {
    final sfId = _soundfontId;
    if (sfId == null) return;

    final key = _frequencyToMidiKey(frequency);
    final velocity = _volumeToVelocity(volume);

    try {
      if (_activeKey != null && _activeKey != key) {
        await _midi.stopNote(sfId: sfId, channel: 0, key: _activeKey!);
      }
      if (_activeKey != key) {
        await _midi.playNote(sfId: sfId, channel: 0, key: key, velocity: velocity);
        _activeKey = key;
      }
    } catch (e) {
      debugPrint('InstrumentEngine playFrequencyContinuous error: $e');
    }
  }

  Future<void> playFrequencyPulse(
    double frequency, {
    double volume = 0.8,
    Duration duration = const Duration(milliseconds: 120),
  }) async {
    final sfId = _soundfontId;
    if (sfId == null) return;

    final key = _frequencyToMidiKey(frequency);
    final velocity = _volumeToVelocity(volume);

    try {
      await _midi.playNote(sfId: sfId, channel: 0, key: key, velocity: velocity);
      await Future<void>.delayed(duration);
      await _midi.stopNote(sfId: sfId, channel: 0, key: key);
      if (_activeKey == key) {
        _activeKey = null;
      }
    } catch (e) {
      debugPrint('InstrumentEngine playFrequencyPulse error: $e');
    }
  }

  Future<void> stop() async {
    final sfId = _soundfontId;
    if (sfId == null) return;

    try {
      if (_activeKey != null) {
        await _midi.stopNote(sfId: sfId, channel: 0, key: _activeKey!);
      }
      await _midi.stopAllNotes(sfId: sfId);
    } catch (e) {
      debugPrint('InstrumentEngine stop error: $e');
    } finally {
      _activeKey = null;
    }
  }

  int _frequencyToMidiKey(double frequency) {
    final value = 69 + (12 * (log(frequency / 440.0) / ln2));
    return value.round().clamp(0, 127);
  }

  int _volumeToVelocity(double volume) {
    return (volume.clamp(0.0, 1.0) * 127).round().clamp(1, 127);
  }
}
