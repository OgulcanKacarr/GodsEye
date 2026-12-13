import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UserSearchLog {
  final String id;
  final String uid;
  final String email;
  final String displayName;
  final String query;
  final String mode;
  final Map<String, dynamic> filters;
  final DateTime? createdAt;

  const UserSearchLog({
    required this.id,
    required this.uid,
    required this.email,
    required this.displayName,
    required this.query,
    required this.mode,
    required this.filters,
    this.createdAt,
  });

  factory UserSearchLog.fromDoc(DocumentSnapshot doc) {
    final rawData = doc.data();
    final Map<String, dynamic> data = rawData is Map
        ? rawData.map(
          (key, value) => MapEntry<String, dynamic>(key.toString(), value),
    )
        : <String, dynamic>{};

    final dynamic ts = data['createdAt'];
    final dynamic rawFilters = data['filters'];

    final Map<String, dynamic> parsedFilters = rawFilters is Map
        ? rawFilters.map(
          (key, value) => MapEntry<String, dynamic>(key.toString(), value),
    )
        : <String, dynamic>{};

    return UserSearchLog(
      id: doc.id,
      uid: (data['uid'] ?? '').toString(),
      email: (data['email'] ?? '').toString(),
      displayName: (data['displayName'] ?? '').toString(),
      query: (data['query'] ?? '').toString(),
      mode: (data['mode'] ?? 'standard').toString(),
      filters: parsedFilters,
      createdAt: ts is Timestamp ? ts.toDate() : null,
    );
  }
}

class SearchAuditService {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  static const String collectionName = 'search_logs';

  SearchAuditService({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  Future<void> recordSearch({
    required String query,
    required String mode,
    Map<String, dynamic> filters = const <String, dynamic>{},
  }) async {
    final String trimmedQuery = query.trim();
    if (trimmedQuery.isEmpty) return;

    final User? user = _auth.currentUser;
    await _firestore.collection(collectionName).add(<String, dynamic>{
      'uid': user?.uid ?? 'anonymous',
      'email': user?.email ?? '',
      'displayName': user?.displayName ?? '',
      'query': trimmedQuery,
      'mode': mode,
      'filters': filters,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<List<UserSearchLog>> fetchUserSearchLogs({
    String? overrideUid,
    int limit = 50,
  }) async {
    final String? targetUid = overrideUid ?? _auth.currentUser?.uid;
    Query queryRef =
        _firestore.collection(collectionName);

    if (targetUid != null && targetUid.isNotEmpty) {
      queryRef = queryRef.where('uid', isEqualTo: targetUid);
    }

    final QuerySnapshot snapshot = await queryRef.get();
    final List<UserSearchLog> logs =
    snapshot.docs.map(UserSearchLog.fromDoc).toList();

    logs.sort((UserSearchLog a, UserSearchLog b) {
    final DateTime ad =
    a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
    final DateTime bd =
    b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
    return bd.compareTo(ad);
    });

    return logs.take(limit).toList();
  }
}