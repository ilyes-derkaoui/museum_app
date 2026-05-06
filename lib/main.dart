import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'screens/home.dart';
import 'services/language_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MuseumApp());
}

class MuseumApp extends StatefulWidget {
  const MuseumApp({super.key});

  @override
  State<MuseumApp> createState() => _MuseumAppState();
}

class _MuseumAppState extends State<MuseumApp> {
  final LanguageService _lang = LanguageService();

  @override
  void initState() {
    super.initState();
    _lang.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _lang.removeListener(() => setState(() {}));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'المتحف المركزي للجيش',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.dark(
          primary: const Color(0xFFC9A84C),
          secondary: const Color(0xFFC9A84C),
          surface: const Color(0xFF0D1B0D),
        ),
        scaffoldBackgroundColor: const Color(0xFF0D1B0D),
        textTheme: GoogleFonts.cairoTextTheme(ThemeData.dark().textTheme),
        appBarTheme: const AppBarTheme(elevation: 0),
      ),
      home: const HomeScreen(),
      builder: (context, child) {
        return Directionality(
          textDirection: LanguageService().isRTL
              ? TextDirection.rtl
              : TextDirection.ltr,
          child: child!,
        );
      },
    );
  }
}
