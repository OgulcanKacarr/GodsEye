import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../model/PersonIntelModel/PersonIntelModel.dart';
import '../PersonIntelFilter/PersonIntelFilter.dart';

class GeoLocationResolver {
  final http.Client _httpClient;

  static const Map<String, (double, double)> _cityCoords = {
    'ADANA': (37.0000, 35.3213),
    'ANKARA': (39.9334, 32.8597),
    'ANTALYA': (36.8969, 30.7133),
    'BURSA': (40.1885, 29.0610),
    'DIYARBAKIR': (37.9144, 40.2306),
    'ERZURUM': (39.9055, 41.2658),
    'ESKISEHIR': (39.7767, 30.5206),
    'GAZIANTEP': (37.0662, 37.3833),
    'ISTANBUL': (41.0082, 28.9784),
    'IZMIR': (38.4237, 27.1428),
    'KAYSERI': (38.7312, 35.4787),
    'KOCAELI': (40.8533, 29.8815),
    'KONYA': (37.8746, 32.4932),
    'MALATYA': (38.3552, 38.3095),
    'MARDIN': (37.3212, 40.7245),
    'MERSIN': (36.8121, 34.6415),
    'SAKARYA': (40.7569, 30.3781),
    'SAMSUN': (41.2867, 36.3300),
    'TRABZON': (41.0027, 39.7168),
    'VAN': (38.4891, 43.4089),
  };

  GeoLocationResolver({http.Client? httpClient})
      : _httpClient = httpClient ?? http.Client();

  Future<(double, double)> resolveForPerson(
      PersonIntelModel person, {
        required String fallbackCityFilter,
        required (double, double) defaultCoords,
      }) async {
    final addr = person.adres.trim();
    final ilce = person.nufusIlce.trim();
    final il = person.nufusIl.trim();

    final candidates = <String>[
      if (addr.isNotEmpty)
        [
          addr,
          if (ilce.isNotEmpty) ilce,
          if (il.isNotEmpty) il,
          'Türkiye',
        ].join(', '),
      if (addr.isNotEmpty) '$addr, Türkiye',
      if (ilce.isNotEmpty || il.isNotEmpty)
        [
          if (ilce.isNotEmpty) ilce,
          if (il.isNotEmpty) il,
          'Türkiye',
        ].join(', '),
    ];

    for (final q in candidates) {
      try {
        final uri = Uri.https('nominatim.openstreetmap.org', '/search', {
          'q': q,
          'format': 'json',
          'limit': '1',
          'addressdetails': '0',
        });

        final res = await _httpClient.get(
          uri,
          headers: const {
            'User-Agent': 'GodsEyeApp/1.0 (contact@godseye.local)',
            'Accept-Language': 'tr',
          },
        );

        if (res.statusCode == 200) {
          final decoded = jsonDecode(res.body);
          if (decoded is List && decoded.isNotEmpty) {
            final first = decoded.first as Map;
            final lat = double.tryParse(first['lat']?.toString() ?? '');
            final lon = double.tryParse(first['lon']?.toString() ?? '');
            if (lat != null && lon != null) {
              return (lat, lon);
            }
          }
        }
      } catch (_) {}
    }

    return fallbackCityCoordinates(
      person,
      cityFilter: fallbackCityFilter,
      defaultCoords: defaultCoords,
    );
  }

  (double, double) fallbackCityCoordinates(
      PersonIntelModel person, {
        required String cityFilter,
        required (double, double) defaultCoords,
      }) {
    final combined = PersonIntelFilter.normalizeTr(
      '${person.adres}$cityFilter${person.nufusIl}${person.nufusIlce}',
    );
    for (final entry in _cityCoords.entries) {
      if (combined.contains(entry.key)) {
        return entry.value;
      }
    }
    return defaultCoords;
  }

  void dispose() {
    _httpClient.close();
  }
}