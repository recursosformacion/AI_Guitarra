// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appName => 'Virtuoso Tuner';

  @override
  String get navHome => 'Inicio';

  @override
  String get navTuner => 'Afinador';

  @override
  String get navRuler => 'Regla';

  @override
  String get navSettings => 'Ajustes';

  @override
  String get navLibrary => 'Biblioteca';

  @override
  String get statusConnected => 'CONECTADO: BT_PEDAL_X1';

  @override
  String statusLatency(String value) {
    return 'LATENCIA: ${value}ms';
  }

  @override
  String get statusLive => 'ENTRADA EN VIVO';

  @override
  String get statusInTune => 'AFINADO';

  @override
  String get statusFlat => 'BEMOL';

  @override
  String get statusSharp => 'SOSTENIDO';

  @override
  String get controlHz => 'Hz';

  @override
  String get controlRef => 'Ref';

  @override
  String get controlMode => 'Modo';

  @override
  String get guitarMode => 'Guitarra';

  @override
  String get chromaticMode => 'Cromático';

  @override
  String get pitchPipeTitle => 'Diapasón SATB';

  @override
  String get sustain => 'Sostener';

  @override
  String get waveform => 'Tipo de Onda';

  @override
  String get volume => 'Volumen';

  @override
  String get soprano => 'Soprano';

  @override
  String get alto => 'Alto';

  @override
  String get tenor => 'Tenor';

  @override
  String get bass => 'Bajo';

  @override
  String get rulerTitle => 'Regla de Trasposición';

  @override
  String rulerCapo(String value) {
    return 'CEJILLA: $value';
  }

  @override
  String get originalKey => 'TONALIDAD ORIGINAL';

  @override
  String get targetKey => 'TONALIDAD OBJETIVO';

  @override
  String get scoreTitle => 'Lector de Partituras';

  @override
  String get scoreHighlight => 'Resaltar Voz';

  @override
  String get localFile => 'Archivo Local';

  @override
  String get googleDrive => 'Google Drive';

  @override
  String get settingsTitle => 'Configuración de Afinación';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get settingsFrequency => 'Frecuencia de Referencia';

  @override
  String get settingsTemperament => 'Temperamento';

  @override
  String get settingsLatency => 'Latencia del Sistema';
}
