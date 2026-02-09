import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'login_page.dart';
import 'main_screen.dart';

/// La [SplashScreen] è la prima pagina mostrata all'utente.
/// Serve per simulare un caricamento iniziale e decidere dove navigare
/// in base allo stato di autenticazione salvato.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  // initState è il metodo che viene chiamato UNA SOLA VOLTA quando il widget viene creato.
  @override
  void initState() {
    super.initState();
    // Avviamo il controllo appena la pagina si apre.
    _checkLoginStatus();
  }

  /// Metodo asincrono per controllare se l'utente è già loggato.
  Future<void> _checkLoginStatus() async {
    // 1. Simuliamo un'attesa di 2 secondi (es. per mostrare il logo all'inizio).
    await Future.delayed(const Duration(seconds: 2));

    // Controllo di sicurezza: "mounted" è true se il widget è ancora sullo schermo.
    // Se l'utente ha chiuso l'app mentre aspettavamo i 2 secondi, mounted sarà false
    // e non dobbiamo fare nulla per evitare errori.
    if (!mounted) return;

    // 2. Chiediamo alle SharedPreferences se risultiamo loggati.
    final prefs = await SharedPreferences.getInstance();

    // Se 'isLogged' non esiste (è null), usiamo 'false' come default.
    final bool isLogged = prefs.getBool('isLogged') ?? false;

    // 3. Navighiamo alla pagina corretta.
    if (mounted) {
      if (isLogged) {
        // Se loggati -> MainScreen (Home)
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const MainScreen()),
        );
      } else {
        // Se NON loggati -> LoginPage
        Navigator.of(
          context,
        ).pushReplacement(MaterialPageRoute(builder: (_) => const LoginPage()));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Costruiamo la UI della Splash Screen.
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo dell'applicazione (Icona grande)
            Icon(Icons.flutter_dash, size: 80, color: Colors.deepPurple),
            SizedBox(height: 20),
            // Rotellina di caricamento
            CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}
