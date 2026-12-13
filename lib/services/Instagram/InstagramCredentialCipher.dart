import 'dart:convert';
import 'dart:math';

class InstagramCredentialCipher {
  static const String version = 'v1-xor-b64';
  static const String _defaultKey = 'GODSEYE_IG_TEST_CIPHER_KEY_2026';

  final String _key;

  const InstagramCredentialCipher({String key = _defaultKey}) : _key = key;

  String encryptSecret(String plainText) {
    if (plainText.isEmpty) return '';

    final random = Random.secure();
    final saltBytes = List<int>.generate(8, (_) => random.nextInt(256));
    final plainBytes = utf8.encode(plainText);
    final keyBytes = utf8.encode(_key);

    final cipherBytes = List<int>.generate(plainBytes.length, (i) {
      final k = keyBytes[i % keyBytes.length];
      final s = saltBytes[i % saltBytes.length];
      return plainBytes[i] ^ k ^ s;
    });

    final payload = jsonEncode({
      'v': version,
      's': base64Encode(saltBytes),
      'c': base64Encode(cipherBytes),
    });

    return base64Encode(utf8.encode(payload));
  }

  String decryptSecret(String encodedPayload) {
    if (encodedPayload.trim().isEmpty) return '';

    try {
      final decodedJsonStr = utf8.decode(base64Decode(encodedPayload.trim()));
      final map = jsonDecode(decodedJsonStr);
      if (map is! Map) return encodedPayload;

      final saltBytes = base64Decode((map['s'] ?? '').toString());
      final cipherBytes = base64Decode((map['c'] ?? '').toString());
      if (saltBytes.isEmpty || cipherBytes.isEmpty) return '';

      final keyBytes = utf8.encode(_key);
      final plainBytes = List<int>.generate(cipherBytes.length, (i) {
        final k = keyBytes[i % keyBytes.length];
        final s = saltBytes[i % saltBytes.length];
        return cipherBytes[i] ^ k ^ s;
      });

      return utf8.decode(plainBytes);
    } catch (_) {
      return encodedPayload;
    }
  }
}