// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Catalan Valencian (`ca`).
class AppLocalizationsCa extends AppLocalizations {
  AppLocalizationsCa([String locale = 'ca']) : super(locale);

  @override
  String get appName => 'Afinador Virtuós';

  @override
  String get navHome => 'Inici';

  @override
  String get navTuner => 'Afinador';

  @override
  String get navRuler => 'Regla';

  @override
  String get navSettings => 'Ajustos';

  @override
  String get navLibrary => 'Biblioteca';

  @override
  String get statusConnected => 'CONNECTAT: BT_PEDAL_X1';

  @override
  String statusLatency(String value) {
    return 'LATÈNCIA: ${value}ms';
  }

  @override
  String get statusLive => 'ENTRADA EN VIU';

  @override
  String get statusInTune => 'AFINAT';

  @override
  String get statusFlat => 'BEMOLL';

  @override
  String get statusSharp => 'SOSTINGUT';

  @override
  String get controlHz => 'Hz';

  @override
  String get controlRef => 'Ref';

  @override
  String get controlMode => 'Mode';

  @override
  String get guitarMode => 'Guitarra';

  @override
  String get chromaticMode => 'Cromàtic';

  @override
  String get pitchPipeTitle => 'Diapasó SATB';

  @override
  String get sustain => 'Sostenir';

  @override
  String get waveform => 'Tipus d\'Ona';

  @override
  String get volume => 'Volum';

  @override
  String get soprano => 'Soprano';

  @override
  String get alto => 'Alt';

  @override
  String get tenor => 'Tenor';

  @override
  String get bass => 'Baix';

  @override
  String get rulerTitle => 'Regla de Trasposició';

  @override
  String rulerCapo(String value) {
    return 'CEJILLA: $value';
  }

  @override
  String get originalKey => 'TONALITAT ORIGINAL';

  @override
  String get targetKey => 'TONALITAT OBJECTIU';

  @override
  String get scoreTitle => 'Lector de Partitures';

  @override
  String get scoreHighlight => 'Ressaltar Veu';

  @override
  String get localFile => 'Arxiu Local';

  @override
  String get googleDrive => 'Google Drive';

  @override
  String get settingsTitle => 'Ajustos d\'Afinació';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get settingsFrequency => 'Freqüència de Referència';

  @override
  String get settingsTemperament => 'Temperament';

  @override
  String get settingsLatency => 'Latència del Sistema';
}
