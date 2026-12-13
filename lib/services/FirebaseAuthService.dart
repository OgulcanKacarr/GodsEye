import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';

import '../constants/AppStrings.dart';
import '../constants/ErrorHandler.dart';
import 'AbstractClassForServices/AbstractAuthService.dart';

class FirebaseAuthService implements AbstractAuthService{
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  ///Aktif kullanıcı id'yi al
  @override
  Future<String?> getCurrentUserId() async {
    return _firebaseAuth.currentUser?.uid;
  }

  ///kullanıcı daha önce  giriş yapmış mı
  @override
  Future<bool> isAuthenticated() async {
    return _firebaseAuth.currentUser != null;
  }

  //Email ve şifre ile giriş yap
  @override
  Future<String?> signIn(String email, String password) async {
    try {
      UserCredential userCredential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return userCredential.user?.uid;
    } on FirebaseAuthException catch (e) {
      throw Exception(ErrorHandler.handleError(e));
    }
  }

  ///Çıkış yap
  @override
  Future<void> signOut() async {
    await _firebaseAuth.signOut();
  }

  ///Kullanıcı oluştur
  @override
  Future<String?> signUp(String email, String password) async {
    try {
      UserCredential userCredential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      await saveUserToFirestore(userCredential.user!);

      return userCredential.user?.uid;
    } on FirebaseAuthException catch (e) {
      throw Exception(ErrorHandler.handleError(e));
    }
  }

  @override
  Future<String?> getCurrentUserEmail() async {
    return _firebaseAuth.currentUser?.email;
  }

  @override
  Future<void> saveUserToFirestore(User user) async {
    try {
      // Kullanıcıyı Firestore'a kaydediyoruz
      await _firestore.collection(AppStrings.users).doc(user.uid).set({
        'email': user.email,
        'uid': user.uid,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print("Error saving user to Firestore: $e");
    }
  }

  @override
  Future<void> deleteUser(String userId) async {
    try {
      await _firestore.collection(AppStrings.users).doc(userId).delete();
    } catch (e) {
      throw Exception("Kullanıcı silme işlemi sırasında hata oluştu.");
    }
  }


}
  
