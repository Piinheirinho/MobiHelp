import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'config/supabase_config.dart';

import 'screens/home_screen.dart';
import 'screens/journey_screen.dart';
import 'screens/stops_screen.dart';
import 'screens/routes_screen.dart';
import 'screens/map_screen.dart';
import 'screens/favorites_screen.dart';
import 'screens/settings_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: SupabaseConfig.url,
    publishableKey: SupabaseConfig.anonKey,
  );

  runApp(const MobiHelpApp());
}

class MobiHelpApp extends StatelessWidget {
  const MobiHelpApp({super.key});

  @override
  Widget build(BuildContext context) {
    const primary = Color(0xFF123B59);

    return MaterialApp(
      title: 'MobiHelp',
      debugShowCheckedModeBanner: false,

      theme: ThemeData(
        useMaterial3: true,

        scaffoldBackgroundColor: const Color(0xFFF4F7FA),

        colorScheme: ColorScheme.fromSeed(
          seedColor: primary,
          brightness: Brightness.light,
        ),

        appBarTheme: const AppBarTheme(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          toolbarHeight: 75,
          centerTitle: false,
        ),

        textTheme: const TextTheme(
          bodyMedium: TextStyle(fontSize: 18),
          bodyLarge: TextStyle(fontSize: 20),
        ),
      ),

      initialRoute: '/',

      routes: {
        '/': (context) => const HomeScreen(),
        '/journey': (context) => const JourneyScreen(),
        '/stops': (context) => const StopsScreen(),
        '/routes': (context) => const RoutesScreen(),
        '/map': (context) => const MapScreen(),
        '/favorites': (context) => const FavoritesScreen(),
        '/settings': (context) => const SettingsScreen(),
      },
    );
  }
}
