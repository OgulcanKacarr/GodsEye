import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../view/auth/LoginPage.dart';
import '../view/home/HomePage.dart'; // dosya adıyla birebir aynı olduğundan emin ol

class AuthSessionService {
  final FirebaseAuth _auth;

  AuthSessionService({FirebaseAuth? auth})
      : _auth = auth ?? FirebaseAuth.instance;

  User? get currentUser => _auth.currentUser;

  Stream<User?> authStateChanges() => _auth.authStateChanges();

  Future<void> secureSignOut(WidgetRef ref) async {
    try {
      ref.invalidate(homePageViewModelProvider);
    } catch (_) {}

    try {
      ref.invalidate(loginPageViewModelProvider);
    } catch (_) {}

    await _auth.signOut();
  }
}