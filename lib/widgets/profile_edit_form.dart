import 'package:flutter/material.dart';

/// Widget Stateless che gestisce SOLO la visualizzazione del form.
/// Non gestisce lo stato (i dati), ma riceve tutto dal widget genitore (ProfilePage).
class ProfileEditForm extends StatelessWidget {
  // Controller per leggere/scrivere nei campi di testo.
  // Vengono passati dal genitore che ne è "proprietario".
  final TextEditingController fullNameController;
  final TextEditingController bioController;
  final TextEditingController birthDateController;
  final TextEditingController avatarController;

  // Callback (funzioni) che vengono chiamate quando l'utente fa qualcosa
  final VoidCallback onSave; // Quando preme "Salva"
  final VoidCallback onSelectDate; // Quando tocca la data

  const ProfileEditForm({
    super.key,
    required this.fullNameController,
    required this.bioController,
    required this.birthDateController,
    required this.avatarController,
    required this.onSave,
    required this.onSelectDate,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // --- URL Immagine ---
        TextFormField(
          controller: avatarController,
          decoration: const InputDecoration(
            labelText: 'URL Immagine Profilo',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.image),
            hintText: 'https://...',
          ),
          keyboardType: TextInputType.url, // Tastiera ottimizzata per URL
        ),
        const SizedBox(height: 10),

        // --- Nome Completo ---
        TextFormField(
          controller: fullNameController,
          decoration: const InputDecoration(
            labelText: 'Nome Completo',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.person_outline),
          ),
        ),
        const SizedBox(height: 10),

        // --- Data di Nascita ---
        // Questo campo è speciale: è "readOnly" perché non vogliamo che l'utente scriva a mano,
        // ma vogliamo che apra il calendario.
        TextFormField(
          controller: birthDateController,
          readOnly: true, // Impedisce la tastiera
          onTap:
              onSelectDate, // Gestisce il tocco chiamando la funzione del genitore
          decoration: const InputDecoration(
            labelText: 'Data di Nascita',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.calendar_month),
            suffixIcon: Icon(Icons.arrow_drop_down),
          ),
        ),
        const SizedBox(height: 10),

        // --- Bio ---
        TextFormField(
          controller: bioController,
          decoration: const InputDecoration(
            labelText: 'Bio',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.description),
          ),
          maxLines: 3, // Permettiamo più righe
        ),
        const SizedBox(height: 20),

        // --- Bottone Salva ---
        ElevatedButton.icon(
          onPressed: onSave,
          icon: const Icon(Icons.save),
          label: const Text('Salva Modifiche'),
          style: ElevatedButton.styleFrom(
            minimumSize: const Size.fromHeight(50), // Bottone alto
            backgroundColor: Colors.deepPurple,
            foregroundColor: Colors.white,
          ),
        ),
      ],
    );
  }
}
