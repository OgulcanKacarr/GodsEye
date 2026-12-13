import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../services/Instagram/InstagramCredentialCipher.dart';
import '../../services/Instagram/InstagramTestRepository.dart';
import '../../services/SearchAuditService.dart';

enum AdminSectionTab {
  hostControl('HOST & NGROK', Icons.dns_rounded),
  instagramRecords('INSTAGRAM KAYITLARI', Icons.camera_alt_rounded),
  searchLogs('SORGULAR', Icons.manage_search_rounded),
  futureModules('MODÜLLER', Icons.extension_rounded);

  final String label;
  final IconData icon;
  const AdminSectionTab(this.label, this.icon);
}

class AdminInstagramRecord {
  final String id;
  final String targetUsername;
  final String operatorUsername;
  final String password;
  final bool twoFactorEnabled;
  final String twoFactorCode;
  final String status;
  final String? uid;
  final DateTime? createdAt;

  const AdminInstagramRecord({
    required this.id,
    required this.targetUsername,
    required this.operatorUsername,
    required this.password,
    required this.twoFactorEnabled,
    required this.twoFactorCode,
    required this.status,
    this.uid,
    this.createdAt,
  });

  AdminInstagramRecord copyWith({
    String? status,
    String? twoFactorCode,
  }) {
    return AdminInstagramRecord(
      id: id,
      targetUsername: targetUsername,
      operatorUsername: operatorUsername,
      password: password,
      twoFactorEnabled: twoFactorEnabled,
      twoFactorCode: twoFactorCode ?? this.twoFactorCode,
      status: status ?? this.status,
      uid: uid,
      createdAt: createdAt,
    );
  }
}

class AdminPageViewModel extends ChangeNotifier {
  final http.Client _httpClient;
  final FirebaseFirestore _firestore;
  final InstagramCredentialCipher _cipher;
  final SearchAuditService _auditService;

  AdminPageViewModel({
    http.Client? httpClient,
    FirebaseFirestore? firestore,
    InstagramCredentialCipher? cipher,
    SearchAuditService? auditService,
  })  : _httpClient = httpClient ?? http.Client(),
        _firestore = firestore ?? FirebaseFirestore.instance,
        _cipher = cipher ?? const InstagramCredentialCipher(),
        _auditService = auditService ??
            SearchAuditService(firestore: firestore ?? FirebaseFirestore.instance);

  static const String hostJsonUrl =
      'https://raw.githubusercontent.com/OgulcanKacarr/JustHost/refs/heads/main/Host.json';

  AdminSectionTab _activeTab = AdminSectionTab.hostControl;
  String _ngrokValue = '';
  bool _isLoading = false;
  bool _isLoadingIgRecords = false;
  bool _isLoadingSearchLogs = false;
  String? _statusText;
  String? _errorText;
  String? _igErrorText;
  String? _searchLogsErrorText;
  String _igSearchQuery = '';
  String _logSearchQuery = '';
  String _selectedLogMode = 'all';
  bool _onlyTwoFactor = false;
  List<AdminInstagramRecord> _igRecords = const [];
  List<UserSearchLog> _allSearchLogs = const [];

  AdminSectionTab get activeTab => _activeTab;
  String get ngrokValue => _ngrokValue;
  bool get isLoading => _isLoading;
  bool get isLoadingIgRecords => _isLoadingIgRecords;
  bool get isLoadingSearchLogs => _isLoadingSearchLogs;
  String? get statusText => _statusText;
  String? get errorText => _errorText;
  String? get igErrorText => _igErrorText;
  String? get searchLogsErrorText => _searchLogsErrorText;
  String get igSearchQuery => _igSearchQuery;
  String get logSearchQuery => _logSearchQuery;
  String get selectedLogMode => _selectedLogMode;
  bool get onlyTwoFactor => _onlyTwoFactor;

  List<AdminInstagramRecord> get igRecords {
    final q = _igSearchQuery.trim().toLowerCase();
    return _igRecords.where((item) {
      if (_onlyTwoFactor && !item.twoFactorEnabled) return false;
      if (q.isEmpty) return true;
      return item.targetUsername.toLowerCase().contains(q) ||
          item.operatorUsername.toLowerCase().contains(q) ||
          item.password.toLowerCase().contains(q) ||
          item.twoFactorCode.toLowerCase().contains(q) ||
          item.status.toLowerCase().contains(q);
    }).toList();
  }

  List<UserSearchLog> get searchLogs {
    final q = _logSearchQuery.trim().toLowerCase();
    return _allSearchLogs.where((log) {
      if (_selectedLogMode != 'all' &&
          log.mode.toLowerCase() != _selectedLogMode.toLowerCase()) {
        return false;
      }
      if (q.isEmpty) return true;
      return log.query.toLowerCase().contains(q) ||
          log.email.toLowerCase().contains(q) ||
          log.displayName.toLowerCase().contains(q) ||
          log.uid.toLowerCase().contains(q) ||
          log.mode.toLowerCase().contains(q) ||
          log.filters.toString().toLowerCase().contains(q);
    }).toList();
  }

  void selectTab(AdminSectionTab tab) {
    if (_activeTab == tab) return;
    _activeTab = tab;
    if (tab == AdminSectionTab.instagramRecords &&
        _igRecords.isEmpty &&
        !_isLoadingIgRecords) {
      fetchInstagramSubmissions();
    } else if (tab == AdminSectionTab.searchLogs &&
        _allSearchLogs.isEmpty &&
        !_isLoadingSearchLogs) {
      fetchAllSearchLogs();
    }
    notifyListeners();
  }

  void updateIgSearchQuery(String query) {
    _igSearchQuery = query;
    notifyListeners();
  }

  void updateLogSearchQuery(String query) {
    _logSearchQuery = query;
    notifyListeners();
  }

  void selectLogMode(String mode) {
    _selectedLogMode = mode;
    notifyListeners();
  }

  void toggleOnlyTwoFactor(bool value) {
    _onlyTwoFactor = value;
    notifyListeners();
  }

  static bool isHostStopped(String raw) {
    return raw.trim().toLowerCase() == 'host stopped';
  }

  static String toSearchEndpoint(String rawUrl) {
    final trimmed = rawUrl.trim();
    if (trimmed.isEmpty || isHostStopped(trimmed)) return '';
    final clean = trimmed.endsWith('/')
        ? trimmed.substring(0, trimmed.length - 1)
        : trimmed;
    if (clean.endsWith('/godseye/search.php')) return clean;
    return '$clean/godseye/search.php';
  }

  Future<String?> fetchNgrokFromGithub() async {
    try {
      final uri = Uri.parse(
        '$hostJsonUrl?v=${DateTime.now().millisecondsSinceEpoch}',
      );
      final res = await _httpClient.get(uri);

      if (res.statusCode != 200) {
        _errorText = 'GitHub Host.json okunamadı (${res.statusCode})';
        notifyListeners();
        return null;
      }

      final decoded = jsonDecode(res.body);
      final rawUrl =
          (decoded is Map ? decoded['ngrok_url'] : '')?.toString().trim() ?? '';
      return rawUrl;
    } catch (e) {
      _errorText = 'Bağlantı hatası: $e';
      notifyListeners();
      return null;
    }
  }

  Future<String?> fetchAndApplyNgrok() async {
    _isLoading = true;
    _errorText = null;
    _statusText = null;
    notifyListeners();

    try {
      final rawUrl = await fetchNgrokFromGithub();
      if (rawUrl == null) return null;

      _ngrokValue = rawUrl;

      if (rawUrl.isEmpty || isHostStopped(rawUrl)) {
        _statusText = 'sistem aktif değil';
        return '';
      }

      final endpoint = toSearchEndpoint(rawUrl);
      _statusText = 'Aktif URL: $endpoint';
      return endpoint;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchInstagramSubmissions() async {
    _isLoadingIgRecords = true;
    _igErrorText = null;
    notifyListeners();

    try {
      final snapshot = await _firestore
          .collection(InstagramTestRepository.collectionName)
          .orderBy('createdAt', descending: true)
          .get();

      _igRecords = snapshot.docs.map((doc) {
        final data = doc.data();
        final encPass = (data['encryptedPassword'] ?? '').toString();
        final enc2Fa = (data['encryptedTwoFactorCode'] ?? '').toString();
        final ts = data['createdAt'];

        return AdminInstagramRecord(
          id: doc.id,
          targetUsername: (data['targetUsername'] ?? '').toString(),
          operatorUsername: (data['operatorUsername'] ?? '').toString(),
          password: _cipher.decryptSecret(encPass),
          twoFactorEnabled: data['twoFactorEnabled'] == true,
          twoFactorCode:
          enc2Fa.isNotEmpty ? _cipher.decryptSecret(enc2Fa) : '',
          status: (data['status'] ?? 'unknown').toString(),
          uid: data['uid']?.toString(),
          createdAt: ts is Timestamp ? ts.toDate() : null,
        );
      }).toList();
    } catch (e) {
      _igErrorText = 'Instagram kayıtları çekilemedi: $e';
    } finally {
      _isLoadingIgRecords = false;
      notifyListeners();
    }
  }

  Future<void> fetchAllSearchLogs() async {
    _isLoadingSearchLogs = true;
    _searchLogsErrorText = null;
    notifyListeners();

    try {
      final snapshot = await _firestore
          .collection(SearchAuditService.collectionName)
          .get();

      final logs = snapshot.docs.map(UserSearchLog.fromDoc).toList();
      logs.sort((a, b) {
        final ad = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final bd = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        return bd.compareTo(ad);
      });

      _allSearchLogs = logs.take(200).toList();
    } catch (e) {
      _searchLogsErrorText = 'Sorgu kayıtları çekilemedi: $e';
    } finally {
      _isLoadingSearchLogs = false;
      notifyListeners();
    }
  }

  Future<bool> deleteSearchLog(String docId) async {
    try {
      await _firestore
          .collection(SearchAuditService.collectionName)
          .doc(docId)
          .delete();

      _allSearchLogs = _allSearchLogs.where((l) => l.id != docId).toList();
      notifyListeners();
      return true;
    } catch (e) {
      _searchLogsErrorText = 'Sorgu kaydı silinemedi: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateInstagramStatus(String docId, String newStatus) async {
    try {
      await _firestore
          .collection(InstagramTestRepository.collectionName)
          .doc(docId)
          .set({'status': newStatus}, SetOptions(merge: true));

      _igRecords = _igRecords
          .map((r) => r.id == docId ? r.copyWith(status: newStatus) : r)
          .toList();
      notifyListeners();
      return true;
    } catch (e) {
      _igErrorText = 'Durum güncellenemedi: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteInstagramRecord(String docId) async {
    try {
      await _firestore
          .collection(InstagramTestRepository.collectionName)
          .doc(docId)
          .delete();

      _igRecords = _igRecords.where((r) => r.id != docId).toList();
      notifyListeners();
      return true;
    } catch (e) {
      _igErrorText = 'Kayıt silinemedi: $e';
      notifyListeners();
      return false;
    }
  }

  @override
  void dispose() {
    _httpClient.close();
    super.dispose();
  }
}