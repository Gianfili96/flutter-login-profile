import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import '../widgets/profile_info_display.dart';
import '../widgets/profile_edit_form.dart';
import '../services/api_service.dart';
import 'login_page.dart';

/// Questa è la pagina del Profilo.
/// Qui l'utente può vedere i suoi dati e modificarli.
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePage();
}

class _ProfilePage extends State<ProfilePage> {
  final _apiService = ApiService();

  // --- STATO DELLA PAGINA ---

  // Variabili per i dati dell'utente
  String _userId = "";
  String _username = "Utente";
  String _fullName = "";
  String _bio = "";
  String _birthDate = "";
  String _createdAt = "";
  String? _avatar;

  // Variabili di controllo UI
  bool _isEditing = false; // Se true, mostra il form di modifica
  bool _isLoading = true; // Se true, mostra la rotellina

  // Controller per gestire i campi di testo del form
  final _fullNameController = TextEditingController();
  final _bioController = TextEditingController();
  final _birthDateController = TextEditingController();
  final _avatarController = TextEditingController();

  /// initState viene chiamato appena la pagina viene creata.
  /// È il posto giusto per caricare i dati iniziali.
  @override
  void initState() {
    super.initState();
    _loadData(); // Avviamo il caricamento
  }

  /// Carica i dati dell'utente.
  /// PRIMA controlla la memoria locale (veloce).
  /// POI scarica i dati aggiornati dall'API (più lento ma preciso).
  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();

    // 1. Carichiamo subito quello che abbiamo in locale per mostrare qualcosa all'utente
    // setState serve ad aggiornare le variabili e ridisegnare la UI.
    setState(() {
      _userId = prefs.getString('userId') ?? "";
      _username = prefs.getString('username') ?? "Utente";
      _fullName = prefs.getString('fullName') ?? _username;
      _bio = prefs.getString('bio') ?? "Nessuna bio.";
      _birthDate = prefs.getString('birthDate') ?? "";
      _createdAt = prefs.getString('createdAt') ?? "";
      _avatar = prefs.getString('avatar');

      // Pre-compiliamo i controller con i dati attuali
      _updateControllers();
      // Nascondiamo la rotellina di caricamento
      _isLoading = false;
    });

    // 2. Se abbiamo un ID utente, proviamo a scaricare i dati freschi dal server
    if (_userId.isNotEmpty) {
      try {
        final userData = await _apiService.getUserProfile(_userId);

        // Se il download va a buon fine E la pagina è ancora aperta (mounted)...
        if (userData != null && mounted) {
          setState(() {
            _username = userData['username'] ?? _username;
            _fullName = userData['fullName'] ?? _fullName;
            _bio = userData['bio'] ?? _bio;
            _birthDate = userData['birthDate'] ?? _birthDate;
            _createdAt = userData['createdAt'] ?? _createdAt;
            _avatar = userData['avatar'];

            // Se NON stiamo modificando, aggiorniamo i campi di testo con i nuovi dati
            if (!_isEditing) _updateControllers();
          });

          // Salviamo i nuovi dati in locale per la prossima volta
          await prefs.setString('username', _username);
          await prefs.setString('fullName', _fullName);
          await prefs.setString('bio', _bio);
          await prefs.setString('birthDate', _birthDate);
          await prefs.setString('createdAt', _createdAt);
          if (_avatar != null) await prefs.setString('avatar', _avatar!);
        }
      } catch (e) {
        debugPrint("Errore API: $e");
        // Se l'API fallisce, l'utente vede comunque i dati locali caricati al passo 1.
      }
    }
  }

  // Helper per copiare i valori dalle stringhe ai controller
  void _updateControllers() {
    _fullNameController.text = _fullName;
    _bioController.text = _bio;
    _birthDateController.text = _birthDate;
    _avatarController.text = _avatar ?? "";
  }

  /// Mostra il calendario per scegliere la data di nascita.
  Future<void> _selectDate() async {
    // showDatePicker mostra il calendario nativo di Android/iOS
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(), // Data di partenza
      firstDate: DateTime(1900), // Data minima selezionabile
      lastDate: DateTime.now(), // Data massima (oggi)
      locale: const Locale('it', 'IT'), // Forza italiano (opzionale)
    );

    // Se l'utente ha scelto una data (non ha premuto annulla)
    if (picked != null) {
      setState(() {
        // Formattiamo la data come AAAA-MM-GG
        _birthDateController.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  /// Salva le modifiche sul server e aggiorna i dati locali.
  Future<void> _saveData() async {
    if (_userId.isEmpty) return;

    // Mostra un avviso "Salvataggio..."
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Salvataggio in corso...')));

    try {
      // Leggiamo i nuovi valori dai campi di testo
      final newFullName = _fullNameController.text;
      final newBio = _bioController.text;
      final newBirthDate = _birthDateController.text;
      final newAvatar = _avatarController.text;

      // Inviamo al server
      final success = await _apiService.updateUserProfile(_userId, {
        'fullName': newFullName,
        'bio': newBio,
        'birthDate': newBirthDate,
        'avatar': newAvatar,
      });

      if (success && mounted) {
        // Se ok, aggiorniamo anche la memoria locale
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('fullName', newFullName);
        await prefs.setString('bio', newBio);
        await prefs.setString('birthDate', newBirthDate);
        if (newAvatar.isNotEmpty) await prefs.setString('avatar', newAvatar);

        if (!mounted) return;

        // Aggiorniamo la UI e usciamo dalla modalità modifica
        setState(() {
          _fullName = newFullName;
          _bio = newBio;
          _birthDate = newBirthDate;
          _avatar = newAvatar;
          _isEditing = false;
        });

        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Profilo aggiornato!')));
      } else {
        throw Exception("Risposta server non valida");
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Errore durante il salvataggio: $e')),
        );
      }
    }
  }

  /// Disconnette l'utente e torna al login.
  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear(); // Cancella tutti i dati salvati

    if (mounted) {
      // Torna alla pagina di Login e rimuove tutto lo stack precedente
      Navigator.of(
        context,
      ).pushReplacement(MaterialPageRoute(builder: (_) => const LoginPage()));
    }
  }

  @override
  void dispose() {
    // Pulizia dei controller
    _fullNameController.dispose();
    _bioController.dispose();
    _birthDateController.dispose();
    _avatarController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Se stiamo ancora caricando i dati iniziali...
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profilo Utente'),
        backgroundColor: const Color.fromARGB(255, 0, 104, 202),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          // Tasto Logout nella barra in alto a destra
          IconButton(icon: const Icon(Icons.logout), onPressed: _logout),
        ],
      ),
      body: Stack(
        children: [
          // SFONDO VIOLA (metà superiore)
          Container(
            height: 200,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color.fromARGB(255, 0, 104, 202), Color.fromARGB(255, 0, 0, 0)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),

          // CONTENUTO SCROLLABILE
          SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 30),
            child: Column(
              
              children: [
                
                // --- AVATAR ---
                Center(
                  child: Container(
                    margin: EdgeInsets.only(top: 20),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 4),
                      boxShadow: const [
                        BoxShadow(blurRadius: 10, color: Colors.black26),
                      ],
                    ),
                    child: CircleAvatar(
                      radius: 60,
                      backgroundColor: Colors.grey.shade200,
                      backgroundImage: _avatar != null && _avatar!.isNotEmpty
                          ? NetworkImage(_avatar!)
                          : null,
                      child: _avatar == null || _avatar!.isEmpty
                          ? const Icon(
                              Icons.person,
                              size: 60,
                              color: Colors.grey,
                            )
                          : null,
                    ),
                  ),
                ),
                const SizedBox(height: 30),

                // --- CONTENUTO (Info o Modifica) ---
                if (!_isEditing)
                  // Widget personalizzato per mostrare i dati (sola lettura)
                  ProfileInfoDisplay(
                    username: _username,
                    fullName: _fullName,
                    bio: _bio,
                    birthDate: _birthDate,
                    createdAt: _createdAt,
                  )
                else
                  // Card con il form di modifica
                  Card(
                    elevation: 5,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      // Widget personalizzato per il form
                      child: ProfileEditForm(
                        fullNameController: _fullNameController,
                        bioController: _bioController,
                        birthDateController: _birthDateController,
                        avatarController: _avatarController,
                        onSave: _saveData,
                        onSelectDate: _selectDate,
                      ),
                    ),
                  ),
                const SizedBox(height: 80), // Spazio extra in fondo
              ],
            ),
          ),
        ],
      ),

      // Tasto Fluttuante (FAB) per passare da modalità lettura a modifica e viceversa
      floatingActionButton: !_isEditing
          ? FloatingActionButton(
              onPressed: () => setState(() => _isEditing = true),
              backgroundColor: const Color.fromARGB(255, 0, 104, 202),
              child: const Icon(Icons.edit),
            )
          : FloatingActionButton(
              onPressed: () {
                setState(() {
                  _updateControllers(); // Resetta le modifiche non salvate
                  _isEditing = false;
                });
              },
              backgroundColor: Colors.grey,
              child: const Icon(Icons.close),
            ),
    );
  }
}
