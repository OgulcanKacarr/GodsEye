import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../model/InstagramTestModel/InstagramTestModel.dart';
import 'InstagramCredentialCipher.dart';

class InstagramTestRepository {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;
  final InstagramCredentialCipher _cipher;

  static const String collectionName = 'instagram_test_requests';

  InstagramTestRepository({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
    InstagramCredentialCipher? cipher,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance,
        _cipher = cipher ?? const InstagramCredentialCipher();

  Future<String> saveEncryptedSubmission({
    required String targetUsername,
    required String operatorUsername,
    required String password,
    required bool twoFactorEnabled,
    String? twoFactorCode,
  }) async {
    final cleanTarget = _normalizeUsername(targetUsername);
    final cleanOperator = _normalizeUsername(operatorUsername);
    final cleanCode = (twoFactorCode ?? '').trim();

    final encryptedPassword = _cipher.encryptSecret(password);
    final encrypted2Fa = twoFactorEnabled && cleanCode.isNotEmpty
        ? _cipher.encryptSecret(cleanCode)
        : null;

    final docRef = _firestore.collection(collectionName).doc();
    final submission = InstagramTestSubmission(
      id: docRef.id,
      targetUsername: cleanTarget,
      operatorUsername: cleanOperator,
      encryptedPassword: encryptedPassword,
      twoFactorEnabled: twoFactorEnabled,
      encryptedTwoFactorCode: encrypted2Fa,
      uid: _auth.currentUser?.uid,
      status: 'queued_for_test',
      createdAt: DateTime.now(),
    );

    await docRef.set(submission.toMap());
    return docRef.id;
  }

  String _normalizeUsername(String raw) {
    return raw.trim().replaceFirst(RegExp(r'^@+'), '').toLowerCase();
  }

  Future<void> attachEncryptedTwoFactorCode({
    required String docId,
    required String twoFactorCode,
  }) async {
    final cleanCode = twoFactorCode.trim();
    if (cleanCode.isEmpty) return;

    final encryptedCode = _cipher.encryptSecret(cleanCode);
    await _firestore.collection(collectionName).doc(docId).set({
      'twoFactorEnabled': true,
      'encryptedTwoFactorCode': encryptedCode,
      'twoFactorUpdatedAt': FieldValue.serverTimestamp(),
      'status': 'two_factor_submitted',
    }, SetOptions(merge: true));
  }
}