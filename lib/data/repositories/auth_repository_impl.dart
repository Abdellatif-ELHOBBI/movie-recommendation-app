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
  String? _displayName;
  String? _photoURL;

  MockUser({required this.uid, this.email, String? displayName, String? photoURL}) {
    _displayName = displayName;
    _photoURL = photoURL;
  }

  @override
  String? get displayName => _displayName;

  @override
  String? get photoURL => _photoURL;

  // L'URL d'accès à votre XAMPP
  final String _baseUrl = kIsWeb ? 'http://127.0.0.1/api_movie.php' : 'http://10.0.2.2/api_movie.php';

  Future<void> _updateProfileOnServer(String? newDisplayName, String? newPhotoURL) async {
    try {
      await http.post(
        Uri.parse(_baseUrl),
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: {
          'action': 'update_profile',
          'user_id': uid,
          'username': newDisplayName ?? _displayName ?? '',
          'icon': newPhotoURL ?? _photoURL ?? '',
        },
      );
    } catch (e) {
      debugPrint('Failed to update profile on server: $e');
    }
  }

  @override
  Future<void> updateDisplayName(String? displayName) async {
    _displayName = displayName;
    await _updateProfileOnServer(_displayName, _photoURL);
  }

  @override
  Future<void> updatePhotoURL(String? photoURL) async {
    _photoURL = photoURL;
    await _updateProfileOnServer(_displayName, _photoURL);
  }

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
    final user = MockUser(
      uid: data['user_id'].toString(), 
      email: email,
      displayName: data['username'],
      photoURL: data['icon'],
    );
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
