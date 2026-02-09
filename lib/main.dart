import 'package:flutter/material.dart';
import 'pages/splash_page.dart';

// Punto di ingresso dell'applicazione Dart.
void main() {
  runApp(const MyApp());
}

/// Widget radice dell'intera applicazione.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter Login Profile',

      // Impostiamo il tema globale dell'app.
      // ColorScheme.fromSeed genera automaticamente una palette di colori armoniosi
      // partendo da un colore base (Deep Purple).
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true, // Abilita il design moderno Material 3
      ),

      // Pagina iniziale mostrata all'avvio: la Splash Screen.
      home: const SplashScreen(),
    );
  }
}
