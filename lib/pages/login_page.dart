import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'main_screen.dart';
import '../services/api_service.dart';

/// La pagina di Login permette all'utente di autenticarsi.
/// Usa un [Form] per validare l'input.
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  // Chiave globale per identificare e validare il Form.
  // Ci permette di dire "Valida tutti i campi qui dentro" in un colpo solo.
  final _formKey = GlobalKey<FormState>();

  // Servizio per comunicare con il server (MockAPI).
  final _apiService = ApiService();

  // Controller: servono per leggere il testo scritto dall'utente nei campi.
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  // Variabile di stato per mostrare il caricamento (rotellina che gira).
  bool _isLoading = false;

  /// Funzione chiamata quando si preme il tasto "ACCEDI".
  Future<void> _login() async {
    // 1. Controlliamo se i campi sono validi (non vuoti, ecc.)
    if (_formKey.currentState!.validate()) {
      // 2. Attiviamo lo stato di caricamento e aggiorniamo la UI
      setState(() => _isLoading = true);

      try {
        // 3. Chiamiamo il servizio API per tentare il login.
        // Usiamo 'await' perché è un'operazione che richiede tempo (rete).
        final user = await _apiService.login(
          _usernameController.text,
          _passwordController.text,
        );

        // Controllo se il widget è ancora "vivo" prima di usare il context
        if (!mounted) return;

        if (user != null) {
          // --- LOGIN SUCCESSO ---

          // 4. Salviamo i dati dell'utente in memoria locale (SharedPreferences)
          // Così l'app si "ricorda" che siamo loggati anche se la chiudiamo.
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('userId', user['id'].toString());
          await prefs.setString(
            'username',
            user['username'] ?? _usernameController.text,
          );
          // Nota: Salvare la password in chiaro non si fa MAI in app reali! Qui è solo per esercizio.
          await prefs.setString('password', _passwordController.text);
          await prefs.setString('fullName', user['fullName'] ?? "");
          await prefs.setString('birthDate', user['birthDate'] ?? "");
          await prefs.setString('createdAt', user['createdAt'] ?? "");

          if (user['avatar'] != null) {
            await prefs.setString('avatar', user['avatar']);
          }

          await prefs.setBool('isLogged', true);

          // 5. Navighiamo alla schermata principale (MainScreen).
          // pushReplacement sostituisce la pagina corrente, così l'utente non può tornare al login col tasto "indietro".
          if (mounted) {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (_) => const MainScreen()),
            );
          }
        } else {
          // --- LOGIN FALLITO ---
          // Mostriamo un messaggio (SnackBar) in basso.
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Login fallito: Username o Password errati'),
            ),
          );
        }
      } catch (e) {
        // Gestione errori di rete o altro
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Errore di connessione o imprevisto')),
          );
        }
      } finally {
        // 6. Alla fine, togliamo sempre il caricamento, sia se va bene sia se va male.
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  /// È importante "distruggere" i controller quando la pagina viene chiusa per liberare memoria.
  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        padding: const EdgeInsets.all(24.0),
        // Decorazione per lo sfondo sfumato (Gradient)
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF6A1B9A), // Deep Purple scuro
              Color(0xFFAB47BC), // Viola più chiaro
              Color(0xFF8E24AA),
            ],
          ),
        ),
        child: Center(
          // SingleChildScrollView permette di scrollare se la tastiera copre i campi
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Icona circolare in alto
                const CircleAvatar(
                  radius: 50,
                  backgroundColor: Colors.white24,
                  child: Icon(Icons.person_pin, size: 60, color: Colors.white),
                ),
                const SizedBox(height: 20),

                // Titolo
                const Text(
                  'Bentornato!',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Accedi al tuo account',
                  style: TextStyle(fontSize: 16, color: Colors.white70),
                ),
                const SizedBox(height: 40),

                // Card bianca che contiene il form
                Card(
                  elevation: 12, // Effetto ombra
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  color: Colors.white,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 32,
                    ),
                    child: Form(
                      key: _formKey, // Colleghiamo la chiave al Form
                      child: Column(
                        children: [
                          // Campo Username
                          TextFormField(
                            controller: _usernameController,
                            decoration: InputDecoration(
                              labelText: 'Username',
                              hintText: 'es. mario_rossi',
                              prefixIcon: const Icon(
                                Icons.account_circle_outlined,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                              filled: true,
                              fillColor: Colors.grey.shade100,
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 16,
                              ),
                            ),
                            // Validazione: controlla se il campo è vuoto
                            validator: (value) => value == null || value.isEmpty
                                ? 'Inserisci username'
                                : null,
                          ),
                          const SizedBox(height: 16),

                          // Campo Password
                          TextFormField(
                            controller: _passwordController,
                            obscureText: true, // Nasconde i caratteri (pallini)
                            decoration: InputDecoration(
                              labelText: 'Password',
                              hintText: '••••••',
                              prefixIcon: const Icon(Icons.lock_outline),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                              filled: true,
                              fillColor: Colors.grey.shade100,
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 16,
                              ),
                            ),
                            validator: (value) => value == null || value.isEmpty
                                ? 'Inserisci password'
                                : null,
                          ),
                          const SizedBox(height: 24),

                          // Bottone ACCEDI
                          SizedBox(
                            width: double.infinity, // Occupa tutta la larghezza
                            height: 54,
                            child: _isLoading
                                ? const Center(
                                    child: CircularProgressIndicator(),
                                  )
                                : ElevatedButton(
                                    onPressed: _login,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF6A1B9A),
                                      foregroundColor: Colors.white,
                                      elevation: 2,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                    ),
                                    child: const Text(
                                      'ACCEDI',
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 1.0,
                                      ),
                                    ),
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
