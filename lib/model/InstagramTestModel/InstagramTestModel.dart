import 'package:cloud_firestore/cloud_firestore.dart';

enum InstagramSubmissionStatus {
  idle,
  submitting,
  waitingTwoFactor,
  queued,
  error,
}

class InstagramTestSubmission {
  final String id;
  final String targetUsername;
  final String operatorUsername;
  final String encryptedPassword;
  final bool twoFactorEnabled;
  final String? encryptedTwoFactorCode;
  final String cipherVersion;
  final String? uid;
  final String status;
  final DateTime createdAt;

  const InstagramTestSubmission({
    required this.id,
    required this.targetUsername,
    required this.operatorUsername,
    required this.encryptedPassword,
    required this.twoFactorEnabled,
    this.encryptedTwoFactorCode,
    this.cipherVersion = 'v1-xor-b64',
    this.uid,
    this.status = 'pending_test_run',
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'targetUsername': targetUsername,
      'operatorUsername': operatorUsername,
      'encryptedPassword': encryptedPassword,
      'twoFactorEnabled': twoFactorEnabled,
      'encryptedTwoFactorCode': encryptedTwoFactorCode,
      'cipherVersion': cipherVersion,
      'uid': uid,
      'status': status,
      'estimatedDurationMinutes': 5,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}