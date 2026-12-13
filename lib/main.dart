import 'package:flutter/material.dart';
import 'models/models.dart';
import 'services/services.dart';
import 'screens/home.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.init();
  final settings = await AppStorage.loadSettings();
  runApp(ManicureNotebookApp(settings: settings));
}

class ManicureNotebookApp extends StatefulWidget {
  final AppSettings settings;
  const ManicureNotebookApp({super.key, required this.settings});
  static ManicureNotebookAppState? of(BuildContext context) =>
      context.findAncestorStateOfType<ManicureNotebookAppState>();
  @override
  State<ManicureNotebookApp> createState() => ManicureNotebookAppState();
}

class ManicureNotebookAppState extends State<ManicureNotebookApp> {
  late ThemeMode _themeMode;
  late bool _phonePreview;

  @override
  void initState() {
    super.initState();
    _themeMode = widget.settings.darkMode ? ThemeMode.dark : ThemeMode.light;
    _phonePreview = widget.settings.phonePreview;
  }

  void setDarkMode(bool dark) => setState(() => _themeMode = dark ? ThemeMode.dark : ThemeMode.light);
  void setPhonePreview(bool enabled) => setState(() => _phonePreview = enabled);
  bool get phonePreview => _phonePreview;

  ThemeData _theme(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    const lightBg = Color(0xFFF4F5F8);
    const darkBg = Color(0xFF101116);
    final scheme = ColorScheme.fromSeed(
      seedColor: dark ? const Color(0xFF9B95FF) : const Color(0xFF655CE6),
      brightness: brightness,
      surface: dark ? const Color(0xFF1B1C23) : Colors.white,
    );
    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: dark ? darkBg : lightBg,
      fontFamily: 'Roboto',
      textTheme: Typography.material2021().black.apply(
        bodyColor: scheme.onSurface,
        displayColor: scheme.onSurface,
        fontFamily: 'Roboto',
      ),
    );
    return base.copyWith(
      appBarTheme: AppBarTheme(
        centerTitle: false,
        backgroundColor: dark ? darkBg : lightBg,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        color: scheme.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant.withValues(alpha: .55)),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surface,
        indicatorColor: scheme.primaryContainer,
        labelTextStyle: WidgetStateProperty.all(const TextStyle(fontSize: 10, fontWeight: FontWeight.w600)),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: scheme.surface,
        indicatorColor: scheme.primaryContainer,
        selectedIconTheme: IconThemeData(color: scheme.primary),
        unselectedIconTheme: IconThemeData(color: scheme.onSurfaceVariant),
        selectedLabelTextStyle: TextStyle(color: scheme.primary, fontSize: 11, fontWeight: FontWeight.w700),
        unselectedLabelTextStyle: TextStyle(color: scheme.onSurfaceVariant, fontSize: 11),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: scheme.primary, width: 1.4)),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: dark ? const Color(0xFF30313A) : const Color(0xFF24252C),
        contentTextStyle: const TextStyle(color: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'LUNE Studio',
    debugShowCheckedModeBanner: false,
    themeMode: _themeMode,
    theme: _theme(Brightness.light),
    darkTheme: _theme(Brightness.dark),
    home: const MasterHomeScreen(),
  );
}
