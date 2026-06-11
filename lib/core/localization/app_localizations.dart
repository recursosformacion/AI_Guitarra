import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ca.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'localization/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ca'),
    Locale('es'),
  ];

  /// No description provided for @appName.
  ///
  /// In es, this message translates to:
  /// **'Virtuoso Tuner'**
  String get appName;

  /// No description provided for @navHome.
  ///
  /// In es, this message translates to:
  /// **'Inicio'**
  String get navHome;

  /// No description provided for @navTuner.
  ///
  /// In es, this message translates to:
  /// **'Afinador'**
  String get navTuner;

  /// No description provided for @navRuler.
  ///
  /// In es, this message translates to:
  /// **'Regla'**
  String get navRuler;

  /// No description provided for @navSettings.
  ///
  /// In es, this message translates to:
  /// **'Ajustes'**
  String get navSettings;

  /// No description provided for @navLibrary.
  ///
  /// In es, this message translates to:
  /// **'Biblioteca'**
  String get navLibrary;

  /// No description provided for @navMetronome.
  ///
  /// In es, this message translates to:
  /// **'Metrónomo'**
  String get navMetronome;

  /// No description provided for @navTraining.
  ///
  /// In es, this message translates to:
  /// **'Entrenamiento'**
  String get navTraining;

  /// No description provided for @navPitchPipe.
  ///
  /// In es, this message translates to:
  /// **'Diapasón'**
  String get navPitchPipe;

  /// No description provided for @navScore.
  ///
  /// In es, this message translates to:
  /// **'Partituras'**
  String get navScore;

  /// No description provided for @statusConnected.
  ///
  /// In es, this message translates to:
  /// **'CONECTADO: BT_PEDAL_X1'**
  String get statusConnected;

  /// No description provided for @statusLatency.
  ///
  /// In es, this message translates to:
  /// **'LATENCIA: {value}ms'**
  String statusLatency(String value);

  /// No description provided for @statusLive.
  ///
  /// In es, this message translates to:
  /// **'ENTRADA EN VIVO'**
  String get statusLive;

  /// No description provided for @statusInTune.
  ///
  /// In es, this message translates to:
  /// **'AFINADO'**
  String get statusInTune;

  /// No description provided for @statusFlat.
  ///
  /// In es, this message translates to:
  /// **'BEMOL'**
  String get statusFlat;

  /// No description provided for @statusSharp.
  ///
  /// In es, this message translates to:
  /// **'SOSTENIDO'**
  String get statusSharp;

  /// No description provided for @statusInactive.
  ///
  /// In es, this message translates to:
  /// **'Afinador inactivo'**
  String get statusInactive;

  /// No description provided for @statusNoPermission.
  ///
  /// In es, this message translates to:
  /// **'Sin permiso de micrófono'**
  String get statusNoPermission;

  /// No description provided for @statusListening.
  ///
  /// In es, this message translates to:
  /// **'Escuchando nota...'**
  String get statusListening;

  /// No description provided for @allowPermission.
  ///
  /// In es, this message translates to:
  /// **'Permitir / Permetre'**
  String get allowPermission;

  /// No description provided for @controlHz.
  ///
  /// In es, this message translates to:
  /// **'Hz'**
  String get controlHz;

  /// No description provided for @controlRef.
  ///
  /// In es, this message translates to:
  /// **'Ref'**
  String get controlRef;

  /// No description provided for @controlMode.
  ///
  /// In es, this message translates to:
  /// **'Modo'**
  String get controlMode;

  /// No description provided for @guitarMode.
  ///
  /// In es, this message translates to:
  /// **'Guitarra'**
  String get guitarMode;

  /// No description provided for @chromaticMode.
  ///
  /// In es, this message translates to:
  /// **'Cromático'**
  String get chromaticMode;

  /// No description provided for @pitchPipeTitle.
  ///
  /// In es, this message translates to:
  /// **'Diapasón SATB'**
  String get pitchPipeTitle;

  /// No description provided for @sustain.
  ///
  /// In es, this message translates to:
  /// **'Sostener'**
  String get sustain;

  /// No description provided for @waveform.
  ///
  /// In es, this message translates to:
  /// **'Tipo de Onda'**
  String get waveform;

  /// No description provided for @volume.
  ///
  /// In es, this message translates to:
  /// **'Volumen'**
  String get volume;

  /// No description provided for @soprano.
  ///
  /// In es, this message translates to:
  /// **'Soprano'**
  String get soprano;

  /// No description provided for @alto.
  ///
  /// In es, this message translates to:
  /// **'Alto'**
  String get alto;

  /// No description provided for @tenor.
  ///
  /// In es, this message translates to:
  /// **'Tenor'**
  String get tenor;

  /// No description provided for @bass.
  ///
  /// In es, this message translates to:
  /// **'Bajo'**
  String get bass;

  /// No description provided for @rulerTitle.
  ///
  /// In es, this message translates to:
  /// **'Regla de Trasposición'**
  String get rulerTitle;

  /// No description provided for @rulerCapo.
  ///
  /// In es, this message translates to:
  /// **'CEJILLA: {value}'**
  String rulerCapo(String value);

  /// No description provided for @originalKey.
  ///
  /// In es, this message translates to:
  /// **'TONALIDAD ORIGINAL'**
  String get originalKey;

  /// No description provided for @targetKey.
  ///
  /// In es, this message translates to:
  /// **'TONALIDAD OBJETIVO'**
  String get targetKey;

  /// No description provided for @scoreTitle.
  ///
  /// In es, this message translates to:
  /// **'Lector de Partituras'**
  String get scoreTitle;

  /// No description provided for @scoreHighlight.
  ///
  /// In es, this message translates to:
  /// **'Resaltar Voz'**
  String get scoreHighlight;

  /// No description provided for @localFile.
  ///
  /// In es, this message translates to:
  /// **'Archivo Local'**
  String get localFile;

  /// No description provided for @googleDrive.
  ///
  /// In es, this message translates to:
  /// **'Google Drive'**
  String get googleDrive;

  /// No description provided for @settingsTitle.
  ///
  /// In es, this message translates to:
  /// **'Configuración de Afinación'**
  String get settingsTitle;

  /// No description provided for @settingsLanguage.
  ///
  /// In es, this message translates to:
  /// **'Idioma'**
  String get settingsLanguage;

  /// No description provided for @settingsFrequency.
  ///
  /// In es, this message translates to:
  /// **'Frecuencia de Referencia'**
  String get settingsFrequency;

  /// No description provided for @settingsTemperament.
  ///
  /// In es, this message translates to:
  /// **'Temperamento'**
  String get settingsTemperament;

  /// No description provided for @settingsLatency.
  ///
  /// In es, this message translates to:
  /// **'Latencia del Sistema'**
  String get settingsLatency;

  /// No description provided for @settingsAudioEngine.
  ///
  /// In es, this message translates to:
  /// **'Motor de audio global'**
  String get settingsAudioEngine;

  /// No description provided for @settingsSoundFont.
  ///
  /// In es, this message translates to:
  /// **'Cargar .sf2'**
  String get settingsSoundFont;

  /// No description provided for @settingsMidiProgram.
  ///
  /// In es, this message translates to:
  /// **'Instrumento MIDI'**
  String get settingsMidiProgram;

  /// No description provided for @metronomeTitle.
  ///
  /// In es, this message translates to:
  /// **'Metrónomo'**
  String get metronomeTitle;

  /// No description provided for @metronomeBpm.
  ///
  /// In es, this message translates to:
  /// **'BPM'**
  String get metronomeBpm;

  /// No description provided for @metronomeTempo.
  ///
  /// In es, this message translates to:
  /// **'Tempo'**
  String get metronomeTempo;

  /// No description provided for @metronomeStart.
  ///
  /// In es, this message translates to:
  /// **'Iniciar'**
  String get metronomeStart;

  /// No description provided for @metronomeStop.
  ///
  /// In es, this message translates to:
  /// **'Detener'**
  String get metronomeStop;

  /// No description provided for @metronomeSound.
  ///
  /// In es, this message translates to:
  /// **'Sonido'**
  String get metronomeSound;

  /// No description provided for @metronomeScreenFlash.
  ///
  /// In es, this message translates to:
  /// **'Destello de pantalla'**
  String get metronomeScreenFlash;

  /// No description provided for @metronomeFlashLed.
  ///
  /// In es, this message translates to:
  /// **'Destello de flash'**
  String get metronomeFlashLed;

  /// No description provided for @trainingTitle.
  ///
  /// In es, this message translates to:
  /// **'Entrenamiento'**
  String get trainingTitle;

  /// No description provided for @trainingStatus.
  ///
  /// In es, this message translates to:
  /// **'Estado'**
  String get trainingStatus;

  /// No description provided for @trainingMatches.
  ///
  /// In es, this message translates to:
  /// **'Aciertos: {matched}/{total}'**
  String trainingMatches(int matched, int total);

  /// No description provided for @trainingPlayScale.
  ///
  /// In es, this message translates to:
  /// **'Reproducir escala y escuchar'**
  String get trainingPlayScale;

  /// No description provided for @trainingReset.
  ///
  /// In es, this message translates to:
  /// **'Reset'**
  String get trainingReset;

  /// No description provided for @trainingListeningTime.
  ///
  /// In es, this message translates to:
  /// **'Tiempo de escucha: {seconds}s'**
  String trainingListeningTime(int seconds);

  /// No description provided for @trainingDetected.
  ///
  /// In es, this message translates to:
  /// **'Detectado: {note} ({frequency} Hz)'**
  String trainingDetected(String note, String frequency);

  /// No description provided for @trainingCompared.
  ///
  /// In es, this message translates to:
  /// **'Comparadas: {compared}/{total}'**
  String trainingCompared(int compared, int total);

  /// No description provided for @targetString.
  ///
  /// In es, this message translates to:
  /// **'Cuerda objetivo'**
  String get targetString;

  /// No description provided for @targetFrequency.
  ///
  /// In es, this message translates to:
  /// **'Objetivo: {hz} Hz'**
  String targetFrequency(String hz);

  /// No description provided for @tuningHintTuned.
  ///
  /// In es, this message translates to:
  /// **'Afinada'**
  String get tuningHintTuned;

  /// No description provided for @tuningHintTighten.
  ///
  /// In es, this message translates to:
  /// **'Subir tensión (apretar clavija)'**
  String get tuningHintTighten;

  /// No description provided for @tuningHintLoosen.
  ///
  /// In es, this message translates to:
  /// **'Bajar tensión (aflojar clavija)'**
  String get tuningHintLoosen;

  /// No description provided for @tuningHintNoMatch.
  ///
  /// In es, this message translates to:
  /// **'No coincide con cuerda estándar'**
  String get tuningHintNoMatch;

  /// No description provided for @tuningHintListen.
  ///
  /// In es, this message translates to:
  /// **'Escucha una cuerda al aire'**
  String get tuningHintListen;

  /// No description provided for @instrumentPiano.
  ///
  /// In es, this message translates to:
  /// **'Piano'**
  String get instrumentPiano;

  /// No description provided for @instrumentOrgan.
  ///
  /// In es, this message translates to:
  /// **'Órgano'**
  String get instrumentOrgan;

  /// No description provided for @instrumentGuitarNylon.
  ///
  /// In es, this message translates to:
  /// **'Guitarra (nylon)'**
  String get instrumentGuitarNylon;

  /// No description provided for @instrumentGuitarSteel.
  ///
  /// In es, this message translates to:
  /// **'Guitarra (steel)'**
  String get instrumentGuitarSteel;

  /// No description provided for @audioSynth.
  ///
  /// In es, this message translates to:
  /// **'Synth'**
  String get audioSynth;

  /// No description provided for @audioMidi.
  ///
  /// In es, this message translates to:
  /// **'MIDI'**
  String get audioMidi;

  /// No description provided for @loading.
  ///
  /// In es, this message translates to:
  /// **'Cargando...'**
  String get loading;

  /// No description provided for @none.
  ///
  /// In es, this message translates to:
  /// **'ninguno'**
  String get none;

  /// No description provided for @soundFontLoaded.
  ///
  /// In es, this message translates to:
  /// **'SoundFont: {name}'**
  String soundFontLoaded(String name);

  /// No description provided for @soundFontNone.
  ///
  /// In es, this message translates to:
  /// **'SoundFont: ninguno'**
  String get soundFontNone;

  /// No description provided for @semitones.
  ///
  /// In es, this message translates to:
  /// **'SEMITONOS / SEMITONS'**
  String get semitones;

  /// No description provided for @measure.
  ///
  /// In es, this message translates to:
  /// **'Compás: {current} / {total}'**
  String measure(int current, int total);

  /// No description provided for @play.
  ///
  /// In es, this message translates to:
  /// **'Tocar / Repr.'**
  String get play;

  /// No description provided for @pause.
  ///
  /// In es, this message translates to:
  /// **'Pausar'**
  String get pause;

  /// No description provided for @source.
  ///
  /// In es, this message translates to:
  /// **'Origen: {label}'**
  String source(String label);

  /// No description provided for @quickAccessMetronome.
  ///
  /// In es, this message translates to:
  /// **'Metrònom / Metr.'**
  String get quickAccessMetronome;

  /// No description provided for @quickAccessTraining.
  ///
  /// In es, this message translates to:
  /// **'Entrenamiento'**
  String get quickAccessTraining;

  /// No description provided for @quickAccessLibrary.
  ///
  /// In es, this message translates to:
  /// **'Biblioteca'**
  String get quickAccessLibrary;

  /// No description provided for @scales.
  ///
  /// In es, this message translates to:
  /// **'Escalas'**
  String get scales;

  /// No description provided for @presets.
  ///
  /// In es, this message translates to:
  /// **'48 presets'**
  String get presets;

  /// No description provided for @bpmValue.
  ///
  /// In es, this message translates to:
  /// **'{bpm} BPM'**
  String bpmValue(int bpm);

  /// No description provided for @major.
  ///
  /// In es, this message translates to:
  /// **'{note} Major'**
  String major(String note);

  /// No description provided for @temperamentEqual.
  ///
  /// In es, this message translates to:
  /// **'Temperamento Igualitario / Temperament Igual'**
  String get temperamentEqual;

  /// No description provided for @temperamentJust.
  ///
  /// In es, this message translates to:
  /// **'Entonación Justa / Entonació Justa'**
  String get temperamentJust;

  /// No description provided for @temperamentPythagorean.
  ///
  /// In es, this message translates to:
  /// **'Afinación Pitagórica / Pitagòrica'**
  String get temperamentPythagorean;

  /// No description provided for @importDriveLink.
  ///
  /// In es, this message translates to:
  /// **'Importar desde enlace de Google Drive'**
  String get importDriveLink;

  /// No description provided for @cancel.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get cancel;

  /// No description provided for @import.
  ///
  /// In es, this message translates to:
  /// **'Importar'**
  String get import;

  /// No description provided for @pasteDriveLink.
  ///
  /// In es, this message translates to:
  /// **'Pega aquí el enlace compartido del PDF'**
  String get pasteDriveLink;

  /// No description provided for @driveError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo extraer el ID del archivo de Drive'**
  String get driveError;

  /// No description provided for @pdfError.
  ///
  /// In es, this message translates to:
  /// **'Error al cargar PDF: {error}'**
  String pdfError(String error);

  /// No description provided for @soundFontError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cargar el SoundFont. Prueba otro .sf2 o revisa CMake 3.22.1 en Android.'**
  String get soundFontError;

  /// No description provided for @soundFontSuccess.
  ///
  /// In es, this message translates to:
  /// **'SoundFont cargado correctamente'**
  String get soundFontSuccess;

  /// No description provided for @firstLoadSoundFont.
  ///
  /// In es, this message translates to:
  /// **'Primero carga un archivo .sf2'**
  String get firstLoadSoundFont;

  /// No description provided for @instrumentalSound.
  ///
  /// In es, this message translates to:
  /// **'Sonido instrumental (MIDI)'**
  String get instrumentalSound;

  /// No description provided for @octave.
  ///
  /// In es, this message translates to:
  /// **'octava'**
  String get octave;

  /// No description provided for @voice.
  ///
  /// In es, this message translates to:
  /// **'Voz'**
  String get voice;

  /// No description provided for @connectedDevice.
  ///
  /// In es, this message translates to:
  /// **'Dispositivo conectado'**
  String get connectedDevice;

  /// No description provided for @connectionQuality.
  ///
  /// In es, this message translates to:
  /// **'Calidad de conexión'**
  String get connectionQuality;

  /// No description provided for @practiceTime.
  ///
  /// In es, this message translates to:
  /// **'Tiempo de práctica'**
  String get practiceTime;

  /// No description provided for @accuracy.
  ///
  /// In es, this message translates to:
  /// **'Precisión'**
  String get accuracy;

  /// No description provided for @streak.
  ///
  /// In es, this message translates to:
  /// **'Racha'**
  String get streak;

  /// No description provided for @days.
  ///
  /// In es, this message translates to:
  /// **'días'**
  String get days;

  /// No description provided for @today.
  ///
  /// In es, this message translates to:
  /// **'Hoy'**
  String get today;

  /// No description provided for @thisWeek.
  ///
  /// In es, this message translates to:
  /// **'Esta semana'**
  String get thisWeek;

  /// No description provided for @thisMonth.
  ///
  /// In es, this message translates to:
  /// **'Este mes'**
  String get thisMonth;

  /// No description provided for @allTime.
  ///
  /// In es, this message translates to:
  /// **'Todo el tiempo'**
  String get allTime;

  /// No description provided for @noData.
  ///
  /// In es, this message translates to:
  /// **'Sin datos'**
  String get noData;

  /// No description provided for @save.
  ///
  /// In es, this message translates to:
  /// **'Guardar'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In es, this message translates to:
  /// **'Eliminar'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In es, this message translates to:
  /// **'Editar'**
  String get edit;

  /// No description provided for @add.
  ///
  /// In es, this message translates to:
  /// **'Añadir'**
  String get add;

  /// No description provided for @remove.
  ///
  /// In es, this message translates to:
  /// **'Eliminar'**
  String get remove;

  /// No description provided for @clear.
  ///
  /// In es, this message translates to:
  /// **'Limpiar'**
  String get clear;

  /// No description provided for @close.
  ///
  /// In es, this message translates to:
  /// **'Cerrar'**
  String get close;

  /// No description provided for @ok.
  ///
  /// In es, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @yes.
  ///
  /// In es, this message translates to:
  /// **'Sí'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In es, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @retry.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get retry;

  /// No description provided for @help.
  ///
  /// In es, this message translates to:
  /// **'Ayuda'**
  String get help;

  /// No description provided for @info.
  ///
  /// In es, this message translates to:
  /// **'Información'**
  String get info;

  /// No description provided for @warning.
  ///
  /// In es, this message translates to:
  /// **'Advertencia'**
  String get warning;

  /// No description provided for @error.
  ///
  /// In es, this message translates to:
  /// **'Error'**
  String get error;

  /// No description provided for @success.
  ///
  /// In es, this message translates to:
  /// **'Éxito'**
  String get success;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ca', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ca':
      return AppLocalizationsCa();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
