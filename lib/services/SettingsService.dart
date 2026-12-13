import 'package:cloud_firestore/cloud_firestore.dart';

import '../constants/AppStrings.dart';

class SettingsService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> setDefaultSettings(String photoLimit, bool isSearchButtonVisible) async {
    try {
      await _firestore.collection(AppStrings.settingsRat).doc('app_config').set({
        'photo_limit': photoLimit,
        'isSearchButtonVisible': isSearchButtonVisible,
      });
    } catch (e) {
      print("Firestore'a ayar eklenirken hata oluştu: $e");
    }
  }
}
