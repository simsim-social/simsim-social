import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'screens/feed_screen.dart';

const purple = Color(0xFF8B2CF5);
const pink = Color(0xFFFF286B);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const url = String.fromEnvironment('SUPABASE_URL');
  const anonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
  if (url.isNotEmpty && anonKey.isNotEmpty) {
    await Supabase.initialize(url: url, anonKey: anonKey);
  }
  runApp(const SimsimApp());
}

class SimsimApp extends StatelessWidget {
  const SimsimApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'سمسم',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF08070B),
        colorScheme: ColorScheme.fromSeed(
          seedColor: purple, brightness: Brightness.dark,
          surface: const Color(0xFF111015),
        ),
        fontFamily: 'Roboto',
        useMaterial3: true,
      ),
      home: const FeedScreen(),
    );
  }
}
