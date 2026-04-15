import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_downloader/flutter_downloader.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:metadata_god/metadata_god.dart';
import 'package:musicapp/firebase_options.dart';
import 'package:musicapp/home.dart';
import 'package:musicapp/login.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import 'dart:ui' as ui;
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  MetadataGod.initialize();
  JustAudioBackground.init(
      androidNotificationChannelId: 'com.yourcompany.yourapp.channel.audio',
      androidNotificationChannelName: 'Audio playback',
      androidNotificationOngoing: true);

  await FlutterDownloader.initialize(debug: true);
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: false,
  );
  runApp(
    ChangeNotifierProvider(
      create: (_) => ThemeNotifier(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  static void setLocale(BuildContext context, Locale newLocale) async {
    _MyAppState? state = context.findAncestorStateOfType<_MyAppState>();

    var prefs = await SharedPreferences.getInstance();
    prefs.setString('languageCode', newLocale.languageCode);

    // ignore: invalid_use_of_protected_member
    state?.setState(() {
      state._locale = newLocale;
    });
  }

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  Locale _locale = ui.window.locale;

  @override
  void initState() {
    super.initState();
    _fetchLocale().then((locale) {
      setState(() {
        _locale = locale;
      });
    });
  }

  Future<Locale> _fetchLocale() async {
    var prefs = await SharedPreferences.getInstance();
    String languageCode = prefs.getString('languageCode') ?? 'en';
    return Locale(languageCode);
  }

  @override
Widget build(BuildContext context) {
  return Consumer<ThemeNotifier>(
    builder: (context, themeNotifier, child) {
      return MaterialApp(
        locale: _locale,
        debugShowCheckedModeBanner: false,
        theme: themeNotifier.currentTheme,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: FutureBuilder<bool>(
          future: checkUsernameExists(),
          builder: (context, snapshot) {
            if (snapshot.hasData) {
              if (snapshot.data == true) {
                return WillPopScope(
                  onWillPop: () async {
                    return false;
                  },
                  child: const Home(),
                );
              } else {
                return WillPopScope(
                  onWillPop: () async {
                    return false;
                  },
                  child: const Login(),
                );
              }
            } else {
              return const Scaffold(
                body: Center(
                  child: CircularProgressIndicator(),
                ),
              );
            }
          },
        ),
      );
    },
  );
}

  Future<bool> checkUsernameExists() async {
    var prefs = await SharedPreferences.getInstance();
    return prefs.containsKey('username');
  }
}

class ThemeNotifier extends ChangeNotifier {
  final ThemeData lightTheme = ThemeData(
    brightness: Brightness.light,
    primaryColor: const Color.fromARGB(255, 226, 226, 226),
    scaffoldBackgroundColor: const Color.fromARGB(255, 226, 226, 226),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      titleTextStyle:
          TextStyle(color: Color.fromARGB(255, 36, 36, 36), fontSize: 20),
      iconTheme: IconThemeData(color: Color.fromARGB(255, 36, 36, 36)),
    ),
    textTheme: const TextTheme(
      bodyLarge: TextStyle(color: Color.fromARGB(255, 36, 36, 36)),
      bodyMedium: TextStyle(color: Color.fromARGB(255, 94, 94, 94)),
      bodySmall: TextStyle(color: Color.fromARGB(255, 184, 184, 184)),
    ),
    colorScheme: const ColorScheme.light(
      primary: Color.fromARGB(255, 36, 36, 36),
      secondary: Color.fromARGB(255, 226, 226, 226),
      onPrimary: Color.fromARGB(255, 226, 226, 226),
      onSecondary: Color.fromARGB(255, 36, 36, 36),
    ),
  );

  final ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,
    primaryColor: const Color.fromARGB(255, 29, 29, 29),
    scaffoldBackgroundColor: const Color.fromARGB(255, 29, 29, 29),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color.fromARGB(255, 29, 29, 29),
      titleTextStyle:
          TextStyle(color: Color.fromARGB(255, 226, 226, 226), fontSize: 20),
      iconTheme: IconThemeData(color: Color.fromARGB(255, 226, 226, 226)),
    ),
    textTheme: const TextTheme(
      bodyLarge: TextStyle(color: Color.fromARGB(255, 226, 226, 226)),
      bodyMedium: TextStyle(color: Color.fromARGB(255, 122, 122, 122)),
      bodySmall: TextStyle(color: Color.fromARGB(255, 73, 73, 73)),
    ),
    colorScheme: const ColorScheme.dark(
      primary: Color.fromARGB(255, 226, 226, 226),
      secondary: Color.fromARGB(255, 29, 29, 29),
      onPrimary: Color.fromARGB(255, 29, 29, 29),
      onSecondary: Color.fromARGB(255, 226, 226, 226),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: MaterialStateProperty.all(Colors.black),
      trackColor: MaterialStateProperty.all(Colors.white),
    ),
  );

  bool _isDarkMode = true;

  bool get isDarkMode => _isDarkMode;

  ThemeNotifier() {
    _loadFromPrefs();
  }

  ThemeData get currentTheme => _isDarkMode ? darkTheme : lightTheme;

  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    _saveToPrefs();
    notifyListeners();
  }

  void _loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    _isDarkMode = prefs.getBool('darkMode') ?? true;
    notifyListeners();
  }

  void _saveToPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setBool('darkMode', _isDarkMode);
  }
}
