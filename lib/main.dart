import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:virtuoso_tuner/core/localization/app_localizations.dart';
import 'package:virtuoso_tuner/core/theme.dart';
import 'package:virtuoso_tuner/features/home/main_navigation_shell.dart';
import 'package:virtuoso_tuner/features/settings/settings_provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    const ProviderScope(
      child: VirtuosoTunerApp(),
    ),
  );
}

class VirtuosoTunerApp extends ConsumerWidget {
  const VirtuosoTunerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);

    return MaterialApp(
      title: 'Virtuoso Tuner',
      debugShowCheckedModeBanner: false,
      theme: ObsidianTheme.darkTheme,
      locale: settings.locale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('es', ''), // Spanish
        Locale('ca', ''), // Catalan
      ],
      home: const MainNavigationShell(),
    );
  }
}
