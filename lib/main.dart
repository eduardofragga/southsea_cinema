import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:southsea_cinema/constants.dart';
import 'package:southsea_cinema/views/home_view.dart';
import 'package:southsea_cinema/views/basket_view.dart';
import 'package:southsea_cinema/views/settings_view.dart';
import 'package:southsea_cinema/repositories/basket_repository.dart';
import 'package:southsea_cinema/database/cinema_db.dart';

void main() {
  runApp(const SouthseaCinemaApp());
}

class SouthseaCinemaApp extends StatefulWidget {
  const SouthseaCinemaApp({super.key});

  @override
  State<SouthseaCinemaApp> createState() => _SouthseaCinemaAppState();
}

class _SouthseaCinemaAppState extends State<SouthseaCinemaApp> {
  late final BasketRepository _basketRepository;
  late final CinemaDatabase _cinemaDatabase;
  late final SharedPreferencesAsync _preferences;

  ThemeMode _themeMode = ThemeMode.dark;

  @override
  void initState() {
    super.initState();
    _basketRepository = BasketRepository();
    _cinemaDatabase = CinemaDatabase();
    _preferences = SharedPreferencesAsync();
    _loadThemeMode();
  }

  Future<void> _loadThemeMode() async {
    final savedTheme = await _preferences.getString('theme_mode');

    if (!mounted) return;

    setState(() {
      if (savedTheme == 'light') {
        _themeMode = ThemeMode.light;
      } else {
        _themeMode = ThemeMode.dark;
      }
    });
  }

  Future<void> _setThemeMode(ThemeMode themeMode) async {
    setState(() {
      _themeMode = themeMode;
    });

    await _preferences.setString('theme_mode', themeMode.name);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Southsea Cinema & Arts Centre",
      debugShowCheckedModeBanner: false,
      darkTheme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: cinemaBackground,
        colorScheme: ColorScheme.fromSeed(
          brightness: Brightness.dark,
          seedColor: cinemaBrand,
          primary: cinemaBrand,
          onPrimary: cinemaFontWhite,
          surface: cinemaSurface,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: cinemaSurface,
          iconTheme: IconThemeData(color: cinemaBrand),
          titleTextStyle: cinemaHeaderStyle,
          elevation: 0,
        ),
      ),
      theme: ThemeData.light().copyWith(
        scaffoldBackgroundColor: const Color(0xFFF5F6F8),
        colorScheme: ColorScheme.fromSeed(
          brightness: Brightness.light,
          seedColor: cinemaBrand,
          primary: cinemaBrandDark,
          onPrimary: Colors.black,
          surface: Colors.white,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: cinemaSurface,
          iconTheme: IconThemeData(color: cinemaBrandDark),
          titleTextStyle: TextStyle(
            color: cinemaSurface,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
          elevation: 0,
        ),
      ),
      themeMode: _themeMode,
      initialRoute: '/',
      routes: {
        '/': (context) => HomeView(
              basketRepository: _basketRepository,
            ),
        '/basket': (context) => BasketView(
              basketRepository: _basketRepository,
              cinemaDatabase: _cinemaDatabase,
            ),
        '/settings': (context) => SettingsView(
              themeMode: _themeMode,
              onThemeModeChanged: _setThemeMode,
            ),
      },
    );
  }
}
