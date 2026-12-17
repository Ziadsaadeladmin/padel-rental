import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';

class AuthService {
  AuthService(this._prefs);

  static const _rememberKey = 'remember_me';
  static const _emailKey = 'remembered_email';

  final SharedPreferences _prefs;
  final _auth = FirebaseAuth.instance;
  final _users = FirebaseFirestore.instance.collection('users');

  bool get rememberMe => _prefs.getBool(_rememberKey) ?? true;
  String get rememberedEmail => _prefs.getString(_emailKey) ?? '';

  Stream<User?> get authChanges => _auth.authStateChanges();

  /// Firebase keeps sessions across restarts, so "remember me" off means
  /// ending the previous session when the app starts again.
  Future<void> applyRememberMe() async {
    if (!rememberMe) await _auth.signOut();
  }

  Future<void> signIn(String email, String password, bool remember) async {
    await _auth.signInWithEmailAndPassword(email: email, password: password);
    await _prefs.setBool(_rememberKey, remember);
    if (remember) {
      await _prefs.setString(_emailKey, email);
    } else {
      await _prefs.remove(_emailKey);
    }
  }

  Future<void> signUp({
    required String name,
    required String email,
    required String password,
    required DateTime birthdate,
  }) async {
    await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    await _prefs.setBool(_rememberKey, true);
    await saveProfile(name: name, birthdate: birthdate);
  }

  /// Everyone signs up as a player; owners are promoted in Firebase console.
  Future<void> saveProfile({
    required String name,
    required DateTime birthdate,
  }) {
    final user = _auth.currentUser!;
    return _users.doc(user.uid).set({
      'name': name,
      'email': user.email,
      'birthdate': Timestamp.fromDate(birthdate),
      'role': 'player',
    });
  }

  Future<void> sendPasswordReset(String email) =>
      _auth.sendPasswordResetEmail(email: email);

  Future<void> signOut() => _auth.signOut();

  /// Emits null when the account has no profile document yet.
  /// Null means the server has no profile. While offline, a profile missing
  /// from the local cache says nothing, so that case is skipped.
  Stream<AppUser?> profile(String uid) => _users
      .doc(uid)
      .snapshots(includeMetadataChanges: true)
      .where((s) => s.exists || !s.metadata.isFromCache)
      .map((s) {
        final data = s.data();
        return data == null ? null : AppUser.fromMap(s.id, data);
      });
}
