import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'routes/app_routes.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url:
        'https://bxfzgscmncfrpjroulxn.supabase.co', // ← paste from Supabase dashboard
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImJ4Znpnc2NtbmNmcnBqcm91bHhuIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzI3NDg0NDMsImV4cCI6MjA4ODMyNDQ0M30.IT0PZFP3NbQs58Ul9FZUhUIbw8LA-SLP7JVunKZZidg', // ← paste your open API key here
  );

  runApp(const DreamTaleApp());
}

// Global helper to access Supabase anywhere in the app
final supabase = Supabase.instance.client;

class DreamTaleApp extends StatelessWidget {
  const DreamTaleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dream Tale',
      debugShowCheckedModeBanner: false,
      routes: AppRoutes.routes,
      initialRoute: AppRoutes.onboarding,
    );
  }
}
