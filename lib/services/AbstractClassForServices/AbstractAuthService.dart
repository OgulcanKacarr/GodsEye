import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';

abstract class AbstractAuthService {
  Future<String?> signUp(String email, String password);
  Future<String?> signIn(String email, String password);
  Future<void> signOut();
  Future<String?> getCurrentUserId();
  Future<bool> isAuthenticated();
  Future<String?> getCurrentUserEmail();
  Future<void> saveUserToFirestore(User user);
  Future<void> deleteUser(String userId);
}
