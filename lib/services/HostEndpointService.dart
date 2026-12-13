import 'dart:convert';

import 'package:http/http.dart' as http;

import 'GodsEyeApiService.dart';

class HostEndpointResolution {
  final String endpoint;
  final bool isStopped;
  final String? statusMessage;

  const HostEndpointResolution({
    required this.endpoint,
    required this.isStopped,
    this.statusMessage,
  });
}

class HostEndpointService {
  final http.Client _httpClient;
  final String hostJsonUrl;

  static const String defaultHostJsonUrl =
      'https://raw.githubusercontent.com/OgulcanKacarr/JustHost/refs/heads/main/Host.json';

  HostEndpointService({
    http.Client? httpClient,
    this.hostJsonUrl = defaultHostJsonUrl,
  }) : _httpClient = httpClient ?? http.Client();

  static bool isHostStopped(String value) {
    final v = value.trim().toLowerCase();
    return v == 'host stopped' || v == 'stopped' || v == 'offline';
  }

  static String buildSearchEndpointFromBase(String rawUrl) {
    final trimmed = rawUrl.trim();
    if (trimmed.isEmpty || isHostStopped(trimmed)) return '';
    final noSlash = trimmed.endsWith('/')
        ? trimmed.substring(0, trimmed.length - 1)
        : trimmed;
    if (noSlash.endsWith('/godseye/search.php')) {
      return noSlash;
    }
    return '$noSlash/godseye/search.php';
  }

  HostEndpointResolution? resolveManualUrl(
      String rawUrl,
      GodsEyeApiService apiService, {
        required String activeStatusPrefix,
      }) {
    final trimmed = rawUrl.trim();
    if (isHostStopped(trimmed)) {
      apiService.updateEndpoint('');
      return const HostEndpointResolution(
        endpoint: '',
        isStopped: true,
        statusMessage: 'sistem aktif değil',
      );
    }

    final resolved = buildSearchEndpointFromBase(trimmed);
    if (resolved.isEmpty) return null;

    apiService.updateEndpoint(resolved);
    return HostEndpointResolution(
      endpoint: resolved,
      isStopped: false,
      statusMessage: '$activeStatusPrefix // $resolved',
    );
  }

  Future<HostEndpointResolution?> fetchRemoteEndpoint(
      GodsEyeApiService apiService,
      ) async {
    try {
      final cacheBustUri = Uri.parse(
        '$hostJsonUrl?t=${DateTime.now().millisecondsSinceEpoch}',
      );
      final res = await _httpClient.get(cacheBustUri);
      if (res.statusCode != 200) return null;

      final decoded = jsonDecode(res.body);
      if (decoded is! Map) return null;

      final rawNgrok = (decoded['ngrok_url'] ?? '').toString().trim();
      if (isHostStopped(rawNgrok)) {
        apiService.updateEndpoint('');
        return const HostEndpointResolution(
          endpoint: '',
          isStopped: true,
          statusMessage: 'sistem aktif değil',
        );
      }

      final resolved = buildSearchEndpointFromBase(rawNgrok);
      if (resolved.isEmpty) return null;

      apiService.updateEndpoint(resolved);
      return HostEndpointResolution(
        endpoint: resolved,
        isStopped: false,
        statusMessage: 'HOST.JSON NGROK AKTİF',
      );
    } catch (_) {
      return null;
    }
  }

  void dispose() {
    _httpClient.close();
  }
}