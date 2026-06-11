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
  String get navMetronome => 'Metrónomo';

  @override
  String get navTraining => 'Entrenamiento';

  @override
  String get navPitchPipe => 'Diapasón';

  @override
  String get navScore => 'Partituras';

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
  String get statusInactive => 'Afinador inactivo';

  @override
  String get statusNoPermission => 'Sin permiso de micrófono';

  @override
  String get statusListening => 'Escuchando nota...';

  @override
  String get allowPermission => 'Permitir / Permetre';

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

  @override
  String get settingsAudioEngine => 'Motor de audio global';

  @override
  String get settingsSoundFont => 'Cargar .sf2';

  @override
  String get settingsMidiProgram => 'Instrumento MIDI';

  @override
  String get metronomeTitle => 'Metrónomo';

  @override
  String get metronomeBpm => 'BPM';

  @override
  String get metronomeTempo => 'Tempo';

  @override
  String get metronomeStart => 'Iniciar';

  @override
  String get metronomeStop => 'Detener';

  @override
  String get metronomeSound => 'Sonido';

  @override
  String get metronomeScreenFlash => 'Destello de pantalla';

  @override
  String get metronomeFlashLed => 'Destello de flash';

  @override
  String get trainingTitle => 'Entrenamiento';

  @override
  String get trainingStatus => 'Estado';

  @override
  String trainingMatches(int matched, int total) {
    return 'Aciertos: $matched/$total';
  }

  @override
  String get trainingPlayScale => 'Reproducir escala y escuchar';

  @override
  String get trainingReset => 'Reset';

  @override
  String trainingListeningTime(int seconds) {
    return 'Tiempo de escucha: ${seconds}s';
  }

  @override
  String trainingDetected(String note, String frequency) {
    return 'Detectado: $note ($frequency Hz)';
  }

  @override
  String trainingCompared(int compared, int total) {
    return 'Comparadas: $compared/$total';
  }

  @override
  String get targetString => 'Cuerda objetivo';

  @override
  String targetFrequency(String hz) {
    return 'Objetivo: $hz Hz';
  }

  @override
  String get tuningHintTuned => 'Afinada';

  @override
  String get tuningHintTighten => 'Subir tensión (apretar clavija)';

  @override
  String get tuningHintLoosen => 'Bajar tensión (aflojar clavija)';

  @override
  String get tuningHintNoMatch => 'No coincide con cuerda estándar';

  @override
  String get tuningHintListen => 'Escucha una cuerda al aire';

  @override
  String get instrumentPiano => 'Piano';

  @override
  String get instrumentOrgan => 'Órgano';

  @override
  String get instrumentGuitarNylon => 'Guitarra (nylon)';

  @override
  String get instrumentGuitarSteel => 'Guitarra (steel)';

  @override
  String get audioSynth => 'Synth';

  @override
  String get audioMidi => 'MIDI';

  @override
  String get loading => 'Cargando...';

  @override
  String get none => 'ninguno';

  @override
  String soundFontLoaded(String name) {
    return 'SoundFont: $name';
  }

  @override
  String get soundFontNone => 'SoundFont: ninguno';

  @override
  String get semitones => 'SEMITONOS / SEMITONS';

  @override
  String measure(int current, int total) {
    return 'Compás: $current / $total';
  }

  @override
  String get play => 'Tocar / Repr.';

  @override
  String get pause => 'Pausar';

  @override
  String source(String label) {
    return 'Origen: $label';
  }

  @override
  String get quickAccessMetronome => 'Metrònom / Metr.';

  @override
  String get quickAccessTraining => 'Entrenamiento';

  @override
  String get quickAccessLibrary => 'Biblioteca';

  @override
  String get scales => 'Escalas';

  @override
  String get presets => '48 presets';

  @override
  String bpmValue(int bpm) {
    return '$bpm BPM';
  }

  @override
  String major(String note) {
    return '$note Major';
  }

  @override
  String get temperamentEqual => 'Temperamento Igualitario / Temperament Igual';

  @override
  String get temperamentJust => 'Entonación Justa / Entonació Justa';

  @override
  String get temperamentPythagorean => 'Afinación Pitagórica / Pitagòrica';

  @override
  String get importDriveLink => 'Importar desde enlace de Google Drive';

  @override
  String get cancel => 'Cancelar';

  @override
  String get import => 'Importar';

  @override
  String get pasteDriveLink => 'Pega aquí el enlace compartido del PDF';

  @override
  String get driveError => 'No se pudo extraer el ID del archivo de Drive';

  @override
  String pdfError(String error) {
    return 'Error al cargar PDF: $error';
  }

  @override
  String get soundFontError =>
      'No se pudo cargar el SoundFont. Prueba otro .sf2 o revisa CMake 3.22.1 en Android.';

  @override
  String get soundFontSuccess => 'SoundFont cargado correctamente';

  @override
  String get firstLoadSoundFont => 'Primero carga un archivo .sf2';

  @override
  String get instrumentalSound => 'Sonido instrumental (MIDI)';

  @override
  String get octave => 'octava';

  @override
  String get voice => 'Voz';

  @override
  String get connectedDevice => 'Dispositivo conectado';

  @override
  String get connectionQuality => 'Calidad de conexión';

  @override
  String get practiceTime => 'Tiempo de práctica';

  @override
  String get accuracy => 'Precisión';

  @override
  String get streak => 'Racha';

  @override
  String get days => 'días';

  @override
  String get today => 'Hoy';

  @override
  String get thisWeek => 'Esta semana';

  @override
  String get thisMonth => 'Este mes';

  @override
  String get allTime => 'Todo el tiempo';

  @override
  String get noData => 'Sin datos';

  @override
  String get save => 'Guardar';

  @override
  String get delete => 'Eliminar';

  @override
  String get edit => 'Editar';

  @override
  String get add => 'Añadir';

  @override
  String get remove => 'Eliminar';

  @override
  String get clear => 'Limpiar';

  @override
  String get close => 'Cerrar';

  @override
  String get ok => 'OK';

  @override
  String get yes => 'Sí';

  @override
  String get no => 'No';

  @override
  String get retry => 'Reintentar';

  @override
  String get help => 'Ayuda';

  @override
  String get info => 'Información';

  @override
  String get warning => 'Advertencia';

  @override
  String get error => 'Error';

  @override
  String get success => 'Éxito';
}
