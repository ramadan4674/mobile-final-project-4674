import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuth;
import 'firebase_options.dart';
import 'providers/auth_provider.dart';
import 'providers/settings_provider.dart';
import 'pages/splash_page.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  FirebaseAuth? auth;
  try {
    if (const bool.fromEnvironment('LOCAL_AUTH') && kDebugMode) {
      final app = await Firebase.initializeApp(
        name: 'local',
        options: const FirebaseOptions(
          apiKey: 'demo-key',
          appId: '1:1234567890:android:abcdef0123456789',
          messagingSenderId: '1234567890',
          projectId: 'demo-tech-store',
        ),
      );
      auth = FirebaseAuth.instanceFor(app: app);
      await auth.useAuthEmulator(
        '127.0.0.1',
        9099,
        automaticHostMapping: false,
      );
    } else {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      auth = FirebaseAuth.instance;
    }
    await auth.authStateChanges().first;
  } catch (error) {
    debugPrint('Firebase configuration unavailable: $error');
  }
  runApp(localizedApp(auth));
}

Widget localizedApp(FirebaseAuth? auth) {
  return EasyLocalization(
    supportedLocales: const [Locale('en'), Locale('ar')],
    path: 'assets/translations',
    fallbackLocale: const Locale('en'),
    child: Builder(
      builder: (context) {
        final initialLanguage = context.locale;
        return MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => AuthProvider(auth)),
            ChangeNotifierProvider(
              create: (_) => SettingsProvider(initialLanguage),
            ),
          ],
          child: const MyApp(),
        );
      },
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => context.tr('app_name'),
      localizationsDelegates: context.localizationDelegates,
      supportedLocales: context.supportedLocales,
      locale: settings.language,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: settings.mode,
      home: const SplashPage(),
    );
  }
}
