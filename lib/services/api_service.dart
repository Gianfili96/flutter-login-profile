import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Servizio responsabile di tutte le chiamate di rete (HTTP).
/// Utilizza il pacchetto [dio] che è molto potente per gestire le API.
class ApiService {
  // L'URL base è l'indirizzo comune a tutte le nostre chiamate.
  // In un'app reale, questo NON dovrebbe essere hardcodato qui ma messo in file di configurazione (.env).
  static const String _baseUrl =
      'https://69846b7e885008c00db120c3.mockapi.io/api/v1';

  // Creiamo un'istanza di Dio configurata con il nostro URL base.
  final Dio _dio = Dio(BaseOptions(baseUrl: _baseUrl));

  /// Metodo per effettuare il login.
  /// Restituisce i dati dell'utente (Map) se le credenziali sono corrette, altrimenti null.
  Future<Map<String, dynamic>?> login(String username, String password) async {
    try {
      // 1. Chiediamo al server l'utente con questo username.
      // GET: Richiediamo dati.
      // queryParameters: aggiunge ?username=... alla fine dell'URL.
      final response = await _dio.get(
        '/Users',
        queryParameters: {'username': username},
      );

      // 200 significa "OK", la richiesta è andata a buon fine.
      if (response.statusCode == 200) {
        final List<dynamic> users = response.data;

        // Se la lista non è vuota, abbiamo trovato almeno un utente con quel nome.
        if (users.isNotEmpty) {
          try {
            // Cerchiamo nella lista l'utente che ha anche la password uguale.
            // Nota: Questo check lato client è necessario perché MockAPI ha filtri limitati
            // e vogliamo essere sicuri che la password coincida esattamente.
            final user = users.firstWhere((u) => u['password'] == password);
            return user as Map<String, dynamic>;
          } catch (e) {
            // Se non troviamo nessuno con la password giusta, firstWhere lancia un errore.
            // Lo catturiamo e restituiamo null.
            return null;
          }
        }
      }
      return null;
    } catch (e) {
      // Se c'è un errore di rete o altro, lo stampiamo in console (debugPrint)
      // e lo rilanciamo (rethrow) così chi ha chiamato questa funzione se ne accorge.
      debugPrint('Errore Login: $e');
      rethrow;
    }
  }

  /// Recupera i dati di un singolo utente dato il suo ID.
  Future<Map<String, dynamic>?> getUserProfile(String id) async {
    try {
      // Chiamata GET a /Users/{id}
      final response = await _dio.get('/Users/$id');

      if (response.statusCode == 200) {
        return response.data as Map<String, dynamic>;
      }
      return null;
    } catch (e) {
      debugPrint('Errore GetProfile: $e');
      rethrow;
    }
  }

  /// Aggiorna i dati di un utente esistente.
  /// [id]: Chi stiamo aggiornando.
  /// [data]: Mappa con i nuovi valori (es. { "bio": "Nuova bio" }).
  Future<bool> updateUserProfile(String id, Map<String, dynamic> data) async {
    try {
      // PUT: Usato per modificare dati esistenti.
      final response = await _dio.put('/Users/$id', data: data);

      // Restituiamo true se il server ci risponde 200 OK.
      return response.statusCode == 200;
    } catch (e) {
      debugPrint('Errore UpdateProfile: $e');
      rethrow;
    }
  }

  /// Scarica la lista di TUTTI gli utenti registrati.
  Future<List<Map<String, dynamic>>> getAllUsers() async {
    try {
      final response = await _dio.get('/Users');

      if (response.statusCode == 200) {
        // Dio ci restituisce una lista dinamica, dobbiamo convertirla (cast)
        // per dire a Dart che è una lista di mappe stringa-dinamica.
        final List<dynamic> data = response.data;
        return data.cast<Map<String, dynamic>>();
      }
      return [];
    } catch (e) {
      debugPrint('Errore GetAllUsers: $e');
      return []; // In caso di errore restituiamo lista vuota invece di rompere l'app
    }
  }
}
