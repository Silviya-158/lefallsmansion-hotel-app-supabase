import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'login_page.dart';   // ✅ ADD THIS
import 'rooms_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://xbvnicxnnuxwnbrklstr.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Inhidm5pY3hubnV4d25icmtsc3RyIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Njk4NTgwMDIsImV4cCI6MjA4NTQzNDAwMn0.pDROdK5h_8qZ6ywgmYz-WKKQZdCb5-ILazOrROKC6l8',
  );

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Hotel App',
      home: Supabase.instance.client.auth.currentUser == null
          ? LoginPage()
          : RoomsPage(),
    );
  }
}