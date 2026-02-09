import 'package:flutter/material.dart';
import '../utils/date_formatter.dart';

/// Un widget molto semplice che serve solo a visualizzare i dati del profilo
/// in modo ordinato quando NON siamo in modalità modifica.
class ProfileInfoDisplay extends StatelessWidget {
  // I dati da mostrare sono "final" perché in uno Stateless widget non cambiano da soli.
  // Se i dati cambiano, il genitore ricostruirà questo widget con i nuovi dati.
  final String username;
  final String fullName;
  final String bio;
  final String birthDate;
  final String createdAt;

  const ProfileInfoDisplay({
    super.key,
    required this.username,
    required this.fullName,
    required this.bio,
    required this.birthDate,
    required this.createdAt,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Username bello grande
        Text(
          "@$username",
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            color: Colors.deepPurple,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),

        // Nome completo
        Text(fullName, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 16),

        // Bio (mostrata solo se c'è testo)
        if (bio.isNotEmpty) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.deepPurple.shade50,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              bio,
              style: const TextStyle(fontStyle: FontStyle.italic),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 16),
        ],

        const Divider(),

        // Riga per la Data di Nascita
        _buildInfoRow(
          context,
          Icons.cake,
          "Data di Nascita",
          // Usiamo la nostra utility per formattare la data (da 2000-01-01 a 01/01/2000)
          DateFormatter.format(birthDate),
        ),

        const SizedBox(height: 8),

        // Riga per la data di iscrizione
        _buildInfoRow(
          context,
          Icons.calendar_today,
          "Iscritto dal",
          DateFormatter.format(createdAt),
        ),
      ],
    );
  }

  // Metodo privato per creare una riga di testo con un'icona.
  // Aiuta a non duplicare codice (DRY - Don't Repeat Yourself).
  Widget _buildInfoRow(
    BuildContext context,
    IconData icon,
    String label,
    String value,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 20, color: Colors.grey),
          const SizedBox(width: 8),
          Text("$label: ", style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(value.isNotEmpty ? value : "N/D"),
        ],
      ),
    );
  }
}
