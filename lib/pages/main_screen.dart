import 'package:flutter/material.dart';
import 'users_list_page.dart';
import 'profile_page.dart';
import 'task_page.dart';

/// Questa è la schermata principale dell'app ("MainScreen").
/// Funge da "contenitore" per le altre pagine e gestisce la navigazione in basso.
///
/// È un [StatefulWidget] perché deve ricordare quale scheda (tab) è attualmente selezionata.
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  // Variabile che tiene traccia dell'indice della pagina visualizzata.
  // 0 = Home, 1 = Compito, 2 = Profilo.
  int _currentIndex = 0;

  // Lista delle pagine che vogliamo mostrare.
  // L'ordine qui deve corrispondere all'ordine delle icone nella BottomNavigationBar.
  final List<Widget> _pages = [
    const UsersListPage(), // Pagina 0: Lista Utenti
    const TaskPage(), // Pagina 1: Compito studenti
    const ProfilePage(), // Pagina 2: Profilo Utente
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      
      // Il 'body' mostra il widget corrispondente all'indice corrente.
      // Esempio: se _currentIndex è 0, mostra _pages[0] (cioè UsersListPage).
      body: _pages[_currentIndex],

      // Barra di navigazione in basso
      bottomNavigationBar: BottomNavigationBar(
        // Indica alla barra quale icona evidenziare come attiva
        currentIndex: _currentIndex,

        // Funzione chiamata quando l'utente tocca un'icona
        onTap: (index) {
          // setState dice a Flutter: "Ehi, è cambiato qualcosa! Ridisegna la UI."
          setState(() {
            _currentIndex = index;
          });
        },

        // Colori per abbellire la barra
        selectedItemColor: const Color.fromARGB(255, 0, 104, 202), // Colore icona attiva
        unselectedItemColor: Colors.grey, // Colore icona inattiva
        // Definizione delle icone (Items)
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(
            icon: Icon(Icons.assignment),
            label: 'Compito',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profilo'),
        ],
      ),
    );
  }
}
