import 'dart:async';
import 'dart:io';

import 'package:connectivity_plus_platform_interface/connectivity_plus_platform_interface.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data/android_logs.dart';
import 'data/app_window.dart';
import 'data/connection.dart';
import 'data/connectivity.dart';
import 'data/crash_reports.dart';
import 'data/desktop_entry.dart';
import 'data/input_filters.dart';
import 'data/language.dart';
import 'data/links.dart';
import 'data/notifications.dart';
import 'data/preferences.dart';
import 'data/secrets.dart';
import 'data/servers.dart';
import 'data/stay_connected.dart';
import 'data/summons.dart';
import 'data/tray.dart';
import 'data/updates.dart';
import 'l10n/app_localizations.dart';
import 'router.dart';
import 'src/rust/api/update.dart';
import 'src/rust/api/voice.dart';
import 'src/rust/frb_generated.dart';
import 'theme.dart';
import 'ui/call_stage.dart';

Future<void> main(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();
  // Started by StayConnectedService.kt without a window: the same app,
  // which connects and waits for summons until someone opens it.
  launchedInBackground = args.contains('--background');
  if (Platform.isLinux) ConnectivityPlatform.instance = LinuxConnectivity();
  // Before anything can set a call key.
  quietAndroidLogs();
  crashReports.watch();
  await RustLib.init();
  if (Platform.isWindows) {
    await useOwnEchoCanceller().catchError(
      (Object e) => debugPrint('the echo canceller of Windows stays: $e'),
    );
  }
  await inputFilters.detect();
  // First: while installing or updating, Velopack may end the process here.
  startUpdates();
  unawaited(registerDesktopEntry());
  // What the 0.5 app left on its servers for UnifiedPush (WLK-48).
  if (Platform.isAndroid) unawaited(forgetOldPushEndpoints(SystemSecrets()));
  runApp(const ProviderScope(retry: retryUnlessLocked, child: WisetalkApp()));
}

class WisetalkApp extends ConsumerWidget {
  const WisetalkApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Starts looking for updates and listening for wisetalk: links, signed
    // in or not.
    ref.watch(updatesProvider);
    ref.watch(linksProvider);
    // Summons while nobody looks, and on Android while Wisetalk is closed.
    ref.watch(summonNotificationsProvider);
    ref.watch(stayConnectedProvider);
    // Closing the window leaves Wisetalk running, on the desktop.
    ref.watch(trayProvider);
    ref.watch(preferencesSavedProvider);
    final router = ref.watch(routerProvider);
    return ValueListenableBuilder(
      valueListenable: ref.watch(preferencesProvider).language,
      builder: (context, language, _) => MaterialApp.router(
        title: 'Wisetalk',
        debugShowCheckedModeBanner: false,
        theme: themeFor(Brightness.light),
        darkTheme: themeFor(Brightness.dark),
        // Picked in Settings, or the system's (asked again when it changes).
        locale: language == null || !languages.containsKey(language)
            ? null
            : localeOf(language),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        localeListResolutionCallback: (wanted, _) => negotiateLocale(wanted),
        routerConfig: router,
        // The small window over other apps shows a screen share alone.
        builder: Platform.isAndroid || isDesktop
            ? (context, child) => Consumer(
                builder: (context, ref, _) => PictureInPictureFrame(
                  pip: ref.watch(connectionProvider).value?.pip,
                  child: child ?? const SizedBox.shrink(),
                ),
              )
            : null,
      ),
    );
  }
}
