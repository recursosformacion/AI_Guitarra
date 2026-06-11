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
