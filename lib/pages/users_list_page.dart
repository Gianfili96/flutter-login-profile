import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'user_profile_page.dart';

/// Pagina che mostra la lista di tutti gli utenti registrati.
/// Utilizza un [FutureBuilder] per gestire il caricamento dei dati asincroni.
class UsersListPage extends StatelessWidget {
  const UsersListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tutti gli Utenti'),
        automaticallyImplyLeading: false, // Disabilita tasto back se presente
        backgroundColor: const Color.fromARGB(255, 0, 104, 202),
        foregroundColor: Colors.white,
      ),
      // FutureBuilder è un widget potentissimo: aspetta che un Future finisca
      // e costruisce la UI in base allo stato (caricamento, errore, dati pronti).
      body: FutureBuilder<List<Map<String, dynamic>>>(
        // La funzione che "promette" di darci la lista di utenti.
        future: ApiService().getAllUsers(),

        // Il builder viene chiamato ogni volta che c'è un aggiornamento di stato.
        builder: (context, snapshot) {
          // 1. Stato di ATTESA (stiamo scaricando i dati).
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          // 2. Stato di ERRORE (qualcosa è andato storto).
          else if (snapshot.hasError) {
            return Center(child: Text("Errore: ${snapshot.error}"));
          }
          // 3. DATI VUOTI o inesistenti.
          else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("Nessun utente trovato."));
          }

          // 4. DATI PRONTI! Possiamo mostrare la lista.
          final users = snapshot.data!;

          // ListView.builder è efficiente per liste lunghe.
          // Crea i widget "figli" solo quando stanno per entrare nello schermo.
          return ListView.builder(
            itemCount: users.length, // Numero totale di utenti
            itemBuilder: (context, index) {
              final user = users[index];
              final avatar = user['avatar'];
              final username = user['username'] ?? 'Utente';
              final fullName = user['fullName'] ?? '';

              return Card(
                elevation: 2,
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListTile(
                  // Avatar circolare a sinistra
                  leading: Hero(
                    tag: "avatar_${user['id']}", 
                  child: 
                   CircleAvatar(
                    backgroundColor: Colors.grey.shade200,
                    // Se c'è un avatar valido mostriamo l'immagine, altrimenti null
                    backgroundImage: (avatar != null && avatar.isNotEmpty)
                        ? NetworkImage(avatar)
                        : null,
                    // Se non c'è immagine, mostriamo un'icona di default
                    child: (avatar == null || avatar.isEmpty)
                        ? const Icon(Icons.person)
                        : null,
                  ),
                ),

                  // Nome e Username
                  title: Text(fullName.isNotEmpty ? fullName : username),
                  subtitle: Text("@$username"),

                  // Icona a destra (freccina)
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),

                  // Potremmo gestire l'onTap qui per andare al dettaglio utente
                  // onTap: () { ... },
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => UserProfilePage(user: user),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
