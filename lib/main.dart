import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const AgendaComercialApp());
}

class AgendaComercialApp extends StatelessWidget {
  const AgendaComercialApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Agenda Comercial',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1A237E),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}
