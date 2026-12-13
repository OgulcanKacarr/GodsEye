import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';
import 'package:encrypt/encrypt.dart' as enc;

class CryptoPayloadService {
  final String _secretKey;

  CryptoPayloadService({String? secretKey})
      : _secretKey = secretKey ??
      const String.fromEnvironment(
        'GODS_EYE_SECRET',
        defaultValue: 'CHANGE_THIS_32_CHAR_SECRET_KEY!',
      );

  enc.Key _deriveAesKey() {
    final digest = sha256.convert(utf8.encode(_secretKey));
    return enc.Key(Uint8List.fromList(digest.bytes));
  }

  List<int> _deriveHmacKey() {
    return sha256.convert(utf8.encode('HMAC::$_secretKey')).bytes;
  }

  String _randomIvBase64() {
    final rnd = Random.secure();
    final ivBytes = List<int>.generate(16, (_) => rnd.nextInt(256));
    return base64Encode(ivBytes);
  }

  /// Düz JSON Map'i şifreli ve HMAC imzalı zarfa dönüştürür.
  String encryptPayload(Map<String, dynamic> data) {
    final key = _deriveAesKey();
    final ivBase64 = _randomIvBase64();
    final iv = enc.IV.fromBase64(ivBase64);

    final encrypter = enc.Encrypter(enc.AES(key, mode: enc.AESMode.cbc));
    final encrypted = encrypter.encrypt(jsonEncode(data), iv: iv);
    final cipherBase64 = encrypted.base64;

    final hmacData = utf8.encode('$ivBase64.$cipherBase64');
    final mac = Hmac(sha256, _deriveHmacKey()).convert(hmacData).toString();

    return jsonEncode({
      'iv': ivBase64,
      'cipher': cipherBase64,
      'mac': mac,
    });
  }

  /// PHP'den gelen şifreli zarfı doğrular ve çözer.
  Map<String, dynamic> decryptPayload(String rawBody) {
    final decoded = jsonDecode(rawBody);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Geçersiz şifreli paket formatı.');
    }

    final ivBase64 = decoded['iv']?.toString() ?? '';
    final cipherBase64 = decoded['cipher']?.toString() ?? '';
    final mac = decoded['mac']?.toString() ?? '';

    if (ivBase64.isEmpty || cipherBase64.isEmpty || mac.isEmpty) {
      throw const FormatException('Eksik şifreleme alanları.');
    }

    final expectedMac = Hmac(sha256, _deriveHmacKey())
        .convert(utf8.encode('$ivBase64.$cipherBase64'))
        .toString();

    if (!_constantTimeEquals(mac, expectedMac)) {
      throw const SecurityException('HMAC doğrulaması başarısız.');
    }

    final key = _deriveAesKey();
    final iv = enc.IV.fromBase64(ivBase64);
    final encrypter = enc.Encrypter(enc.AES(key, mode: enc.AESMode.cbc));
    final plainText = encrypter.decrypt64(cipherBase64, iv: iv);

    final parsed = jsonDecode(plainText);
    if (parsed is! Map<String, dynamic>) {
      throw const FormatException('Çözülen veri JSON nesnesi değil.');
    }
    return parsed;
  }

  bool _constantTimeEquals(String a, String b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (int i = 0; i < a.length; i++) {
      diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return diff == 0;
  }
}

class SecurityException implements Exception {
  final String message;
  const SecurityException(this.message);

  @override
  String toString() => message;
}