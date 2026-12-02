import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:audio_session/audio_session.dart';
import 'package:voicemood/features/dashboard/dashboard_preview.dart';
import 'package:voicemood/features/settings/theme_provider.dart'; 
// import 'package:voicemood/features/auth/presentations/login_screen.dart'; 

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

final session = await AudioSession.instance;
  await session.configure(const AudioSessionConfiguration.speech());

  runApp(
    const ProviderScope(
      child: MyApp(),
    ),
  );
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch the global theme mode
    final themeMode = ref.watch(themeProvider);

    return MaterialApp(
      title: 'VoiceMood',
      debugShowCheckedModeBanner: false,
      
      // Theme Modes
      themeMode: themeMode,
      
      
      theme: ThemeData(
        brightness: Brightness.light,
        scaffoldBackgroundColor: const Color(0xFFF4F6F9), // Clean soft light gray
        primaryColor: const Color(0xFF6C63FF),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          iconTheme: IconThemeData(color: Colors.black87),
          titleTextStyle: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold, fontSize: 20),
        ),
      ),

      // --- DARK THEME CONFIGURATION (Your custom dark aesthetic) ---
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0B0D17), // Deep dark base
        primaryColor: const Color(0xFF6C63FF),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          iconTheme: IconThemeData(color: Colors.white),
          titleTextStyle: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20),
        ),
      ),

      home: const DashboardPreviewScreen(),
    );
  }
}
