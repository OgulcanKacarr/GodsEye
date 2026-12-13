import 'package:http/http.dart' as http;

import '../model/PersonIntelModel/PersonIntelModel.dart';
import 'CryptoPayloadService.dart';

class GodsEyeSearchResponse {
  final bool ok;
  final String query;
  final String queryType;
  final bool includeAddress;
  final String? aiComment;
  final Map<String, dynamic>? wpData;
  final List<PersonIntelModel> records;
  final String? error;

  const GodsEyeSearchResponse({
    required this.ok,
    required this.query,
    required this.queryType,
    this.includeAddress = false,
    this.aiComment,
    this.wpData,
    this.records = const [],
    this.error,
  });
}

class GodsEyeApiService {
  String endpointUrl;
  final CryptoPayloadService _crypto;
  final http.Client _client;

  GodsEyeApiService({
    required this.endpointUrl,
    CryptoPayloadService? crypto,
    http.Client? client,
  })  : _crypto = crypto ?? CryptoPayloadService(),
        _client = client ?? http.Client();

  void updateEndpoint(String newUrl) {
    endpointUrl = newUrl.trim();
  }

  Future<GodsEyeSearchResponse> search(
      String query, {
        bool includeAddress = false,
        bool familySearch = false,
        bool wpSearch = false,
        String city = '',
        String district = '',
        String motherName = '',
        String fatherName = '',
        int? ageExact,
        int? ageMax,
        int? ageMin,
      }) async {
    final cleanEndpoint = endpointUrl.trim();
    if (cleanEndpoint.isEmpty || cleanEndpoint.contains('BURAYA_NGROK_URL')) {
      return GodsEyeSearchResponse(
        ok: false,
        query: query,
        queryType: 'unknown',
        includeAddress: includeAddress,
        error:
        'Aktif ngrok sunucu adresi yok (Host stopped veya tanımlanmamış).',
      );
    }

    final encryptedBody = _crypto.encryptPayload({
      'query': query.trim(),
      'include_address': includeAddress,
      'family_search': familySearch,
      'wp_search': wpSearch,
      'city': city.trim(),
      'district': district.trim(),
      'mother_name': motherName.trim(),
      'father_name': fatherName.trim(),
      'age_exact': ageExact,
      'age_max': ageMax,
      'age_min': ageMin,
      'timestamp': DateTime.now().toUtc().toIso8601String(),
    });

    final response = await _client.post(
      Uri.parse(cleanEndpoint),
      headers: {
        'Content-Type': 'application/json; charset=utf-8',
        'ngrok-skip-browser-warning': 'true',
      },
      body: encryptedBody,
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        'Sunucu yanıt hatası (${response.statusCode}): ${response.body}',
      );
    }

    final Map<String, dynamic> decrypted = _crypto.decryptPayload(response.body);
    final bool ok = decrypted['ok'] == true;

    Map<String, dynamic>? wpData;
    final rawWp = decrypted['wp_data'];
    if (rawWp is Map<String, dynamic>) {
      wpData = rawWp;
    } else if (rawWp is Map) {
      wpData = Map<String, dynamic>.from(rawWp);
    }

    final rawRecords = decrypted['records'];
    final List<PersonIntelModel> records = [];
    if (rawRecords is List) {
      for (final item in rawRecords) {
        if (item is Map<String, dynamic>) {
          records.add(PersonIntelModel.fromJson(item));
        } else if (item is Map) {
          records.add(
            PersonIntelModel.fromJson(Map<String, dynamic>.from(item)),
          );
        }
      }
    }

    return GodsEyeSearchResponse(
      ok: ok,
      query: (decrypted['query'] ?? query).toString(),
      queryType: (decrypted['query_type'] ?? 'auto').toString(),
      includeAddress: decrypted['include_address'] == true || includeAddress,
      aiComment: decrypted['ai_comment']?.toString().trim(),
      wpData: wpData,
      records: records,
      error: decrypted['error']?.toString(),
    );
  }

  void dispose() {
    _client.close();
  }
}