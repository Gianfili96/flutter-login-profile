import 'package:flutter/material.dart';

/// Pagina che mostra le istruzioni per il compito a casa.
/// È una pagina statica (Stateless) perché il testo non cambia.
class TaskPage extends StatelessWidget {
  const TaskPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Compito'),
        backgroundColor: const Color.fromARGB(255, 0, 104, 202),
        foregroundColor: Colors.white,
      ),
      body: Container(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          // ListView permette di scorrere se il contenuto è troppo lungo
          children: [
            // Costruiamo i vari blocchi di testo usando una funzione helper
            _buildTaskItem(
              context,
              "1. Navigazione Profilo",
              "Al click sui singoli utenti nella lista devi aprire una pagina con il loro profilo.",
            ),
            _buildTaskItem(
              context,
              "2. Fetch Dati",
              "In quella pagina devo riscaricare i dati di quel profilo.",
            ),
            _buildTaskItem(
              context,
              "3. Permessi Modifica",
              "Non devi poter modificare i dati di altri utenti, ma solo del tuo profilo.",
            ),
            _buildTaskItem(
              context,
              "4. Grafica",
              "Cambia la grafica dell'app a tuo piacimento: usa le decoration di Container.",
            ),

            const Divider(height: 30),

            // Item "Extra" evidenziato diversamente
            _buildTaskItem(
              context,
              "EXTRA: Hero Animation",
              "Usa un Hero per animare l'immagine di un utente nella lista per andare a finire nella pagina Profilo di quell'utente.",
              isExtra: true,
            ),
          ],
        ),
      ),
    );
  }

  // Funzione helper per creare card stilizzate per ogni punto del compito.
  // Parametri opzionali tra graffe { }: isExtra è false di default.
  Widget _buildTaskItem(
    BuildContext context,
    String title,
    String description, {
    bool isExtra = false,
  }) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      // Cambiamo colore sfondo se è un extra
      color: isExtra ? Colors.amber.shade50 : Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                // Cambiamo colore testo se è un extra
                color: isExtra ? Colors.orange.shade800 : const Color.fromARGB(255, 0, 104, 202),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              description,
              style: const TextStyle(fontSize: 16, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }
}
