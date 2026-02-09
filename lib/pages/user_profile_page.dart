import 'package:flutter/material.dart';
import '../services/api_service.dart';

class UserProfilePage extends StatefulWidget {
  final Map<String, dynamic> user;

  const UserProfilePage({super.key, required this.user});

  @override
  State<UserProfilePage> createState() => _UserProfilePageState();
}

class _UserProfilePageState extends State<UserProfilePage> {
  final _apiService = ApiService();

  late String _userId;
  String _fullName = "";
  String _username = "";
  String _birthDate = "";
  String _createdAt = "";
  String? _avatar;

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();

    // 1. Carico subito i dati passati dalla lista (veloce)
    _loadInitialData();

    // 2. Poi scarico i dati aggiornati dal server
    _fetchUpdatedData();
  }

  void _loadInitialData() {
    final user = widget.user;

    _userId = user['id'].toString();
    _fullName = user['fullName'] ?? "Utente";
    _username = user['username'] ?? "";
    _birthDate = user['birthDate'] ?? "N/D";
    _createdAt = user['createdAt'] ?? "N/D";
    _avatar = user['avatar'];

    setState(() => _isLoading = false);
  }

  Future<void> _fetchUpdatedData() async {
    try {
      final freshUser = await _apiService.getUserProfile(_userId);

      if (freshUser != null && mounted) {
        setState(() {
          _fullName = freshUser['fullName'] ?? _fullName;
          _username = freshUser['username'] ?? _username;
          _birthDate = freshUser['birthDate'] ?? _birthDate;
          _createdAt = freshUser['createdAt'] ?? _createdAt;
          _avatar = freshUser['avatar'] ?? _avatar;
        });
      }
    } catch (e) {
      debugPrint("Errore nel fetch dati utente: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_fullName),
        backgroundColor: const Color.fromARGB(255, 0, 106, 202),
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Avatar
                  CircleAvatar(
                    radius: 60,
                    backgroundColor: Colors.grey.shade200,
                    backgroundImage: (_avatar != null && _avatar!.isNotEmpty)
                        ? NetworkImage(_avatar!)
                        : null,
                    child: (_avatar == null || _avatar!.isEmpty)
                        ? const Icon(Icons.person, size: 60)
                        : null,
                  ),

                  const SizedBox(height: 20),

                  // Nome completo
                  Text(
                    _fullName,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Username
                  Text(
                    '@$_username',
                    style: const TextStyle(
                      fontSize: 18,
                      color: Colors.grey,
                    ),
                  ),

                  const SizedBox(height: 30),

                  _infoRow('Data di nascita', _birthDate),
                  _infoRow('Creato il', _createdAt),
                  _infoRow('ID Utente', _userId),
                ],
              ),
            ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Text(
            '$label: ',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }
}
