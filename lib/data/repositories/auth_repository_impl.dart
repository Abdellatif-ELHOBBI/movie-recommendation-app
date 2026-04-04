import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:firebase_auth/firebase_auth.dart' as fa; // We mock the UserCredential class to avoid huge refactoring of the provider
import 'package:flutter/foundation.dart';
import '../../domain/repositories/auth_repository.dart';
import 'dart:async';

// Classe Mock pour imiter l'entité User de Firebase tout en utilisant notre Backend
class MockUser implements fa.User {
  @override final String uid;
  @override final String? email;
  MockUser({required this.uid, this.email});
  @override dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class MockUserCredential implements fa.UserCredential {
  @override final fa.User user;
  MockUserCredential(this.user);
  @override dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class AuthRepositoryImpl implements AuthRepository {
  // L'URL d'accès à votre XAMPP depuis Google Chrome (ou depuis Android Emulator si vous changez un jour)
  final String baseUrl = kIsWeb ? 'http://127.0.0.1/api_movie.php' : 'http://10.0.2.2/api_movie.php';
  
  fa.User? _currentUser;
  final StreamController<fa.User?> _authStateController = StreamController<fa.User?>.broadcast();

  AuthRepositoryImpl() {
    // Initialement déconnecté
    _authStateController.add(null);
  }

  @override
  Stream<fa.User?> get authStateChanges async* {
    yield _currentUser;
    yield* _authStateController.stream;
  }

  @override
  fa.User? get currentUser => _currentUser;

  Future<Map<String, dynamic>> _sendApiRequest(String action, String email, String password) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {'Content-Type': 'application/x-www-form-urlencoded'},
      body: {
        'action': action,
        'email': email,
        'password': password,
      },
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data['status'] == 'success') {
        return data; // Succès
      } else {
        throw Exception(data['message'] ?? 'Erreur Serveur (SQL)');
      }
    } else {
      throw Exception('Impossible de contacter XAMPP. Vérifiez qu\'Apache et MySQL sont démarrés !');
    }
  }

  @override
  Future<fa.UserCredential> signInWithEmailPassword(String email, String password) async {
    final data = await _sendApiRequest('login', email, password);
    final user = MockUser(uid: data['user_id'].toString(), email: email);
    _currentUser = user;
    _authStateController.add(user);
    return MockUserCredential(user);
  }

  @override
  Future<fa.UserCredential> signUpWithEmailPassword(String email, String password) async {
    final data = await _sendApiRequest('register', email, password);
    final user = MockUser(uid: data['user_id'].toString(), email: email);
    _currentUser = user;
    _authStateController.add(user);
    return MockUserCredential(user);
  }

  @override
  Future<void> signOut() async {
    _currentUser = null;
    _authStateController.add(null);
  }

  @override
  Future<fa.UserCredential?> signInWithGoogle() async {
    throw UnimplementedError('Google Sign-In non implémenté sous MySQL.');
  }
}
