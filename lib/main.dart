import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'pages/dashboard/dashboard_page.dart';

void main() => runApp(const NexusTrackApp());

class NexusTrackApp extends StatelessWidget {
  const NexusTrackApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Nexus Track',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.dark,
      theme: ThemeData.dark().copyWith(
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.transparent,
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF00FFD1),
          secondary: Colors.cyanAccent,
        ),
        textTheme: GoogleFonts.orbitronTextTheme(
          ThemeData.dark(useMaterial3: true).textTheme,
        ),
      ),
      home: const DashboardPage(),
    );
  }
}