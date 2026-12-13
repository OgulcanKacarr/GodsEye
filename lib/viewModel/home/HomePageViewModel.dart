import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../model/PersonIntelModel/PersonIntelModel.dart';
import '../../services/AuthSessionService.dart';
import '../../services/GodsEyeApiService.dart';
import '../../services/HostEndpointService.dart';
import '../../services/SearchAuditService.dart';
import '../../view/admin/AdminPage.dart';
import '../../widgets/PersonExportHelper.dart';
import 'GeoLocationResolver/GeoLocationResolver.dart';
import 'PersonIntelFilter/PersonIntelFilter.dart';

class IpLookupResult {
  final String query;
  final String country;
  final String countryCode;
  final String region;
  final String regionName;
  final String city;
  final String zip;
  final double? lat;
  final double? lon;
  final String timezone;
  final String isp;

  const IpLookupResult({
    required this.query,
    required this.country,
    required this.countryCode,
    required this.region,
    required this.regionName,
    required this.city,
    required this.zip,
    required this.lat,
    required this.lon,
    required this.timezone,
    required this.isp,
  });

  factory IpLookupResult.fromJson(Map<String, dynamic> json, String fallbackIp) {
    final rawLat = json['lat'];
    final rawLon = json['lon'];
    return IpLookupResult(
      query: (json['query'] ?? fallbackIp).toString(),
      country: (json['country'] ?? '').toString(),
      countryCode: (json['countryCode'] ?? '').toString(),
      region: (json['region'] ?? '').toString(),
      regionName: (json['regionName'] ?? '').toString(),
      city: (json['city'] ?? '').toString(),
      zip: (json['zip'] ?? '').toString(),
      lat: rawLat is num ? rawLat.toDouble() : double.tryParse('$rawLat'),
      lon: rawLon is num ? rawLon.toDouble() : double.tryParse('$rawLon'),
      timezone: (json['timezone'] ?? '').toString(),
      isp: (json['isp'] ?? '').toString(),
    );
  }
}

class WpLookupResult {
  final String about;
  final String countryCode;
  final String phone;
  final String profilePic;

  const WpLookupResult({
    required this.about,
    required this.countryCode,
    required this.phone,
    required this.profilePic,
  });

  factory WpLookupResult.fromMap(Map<String, dynamic> map, String fallbackPhone) {
    return WpLookupResult(
      about: (map['about'] ?? 'Bilgi yok').toString(),
      countryCode: (map['countryCode'] ?? 'Bilinmiyor').toString(),
      phone: (map['phone'] ?? fallbackPhone).toString(),
      profilePic: (map['profilePic'] ?? '').toString(),
    );
  }
}

class TargetPin {
  final String id;
  final String title;
  final String subtitle;
  final String locationLabel;
  final double lat;
  final double lng;
  final PersonIntelModel? person;

  const TargetPin({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.locationLabel,
    required this.lat,
    required this.lng,
    this.person,
  });
}

class HomePageViewModel extends ChangeNotifier {
  final GodsEyeApiService _apiService;
  final http.Client _httpClient;
  final GeoLocationResolver _geoResolver;
  final HostEndpointService _endpointService;
  final SearchAuditService _auditService;
  AuthSessionService? _authSessionField;

  AuthSessionService get _authSession =>
      _authSessionField ??= AuthSessionService();

  static const String githubHostJsonUrl =
      HostEndpointService.defaultHostJsonUrl;

  static const String defaultNgrokEndpoint = String.fromEnvironment(
    'GODS_EYE_ENDPOINT',
    defaultValue:
    'https://44fe-88-230-85-210.ngrok-free.app/godseye/search.php',
  );

  HomePageViewModel({
    GodsEyeApiService? apiService,
    http.Client? httpClient,
    GeoLocationResolver? geoResolver,
    HostEndpointService? endpointService,
    AuthSessionService? authSession,
    SearchAuditService? auditService,
  })  : _apiService =
      apiService ?? GodsEyeApiService(endpointUrl: defaultNgrokEndpoint),
        _httpClient = httpClient ?? http.Client(),
        _geoResolver = geoResolver ?? GeoLocationResolver(httpClient: httpClient),
        _endpointService = endpointService ??
            HostEndpointService(
              httpClient: httpClient,
              hostJsonUrl: githubHostJsonUrl,
            ),
        _auditService = auditService ?? SearchAuditService(),
        _authSessionField = authSession;

  String _activeEndpoint = defaultNgrokEndpoint;
  String _query = '';
  String _queryType = '';
  bool _includeAddress = false;
  bool _familySearch = false;
  bool _ipSearchMode = false;
  bool _wpSearchMode = false;
  bool _warMode = false;

  String _cityFilter = '';
  String _districtFilter = '';
  String _motherNameFilter = '';
  String _fatherNameFilter = '';
  String _ageMode = 'none';
  int? _ageValue;

  bool _isScanning = false;
  bool _isExporting = false;
  bool _isSigningOut = false;
  String? _copiedTag;
  String? _statusText;
  String? _errorText;
  String? _aiComment;
  IpLookupResult? _ipResult;
  WpLookupResult? _wpResult;
  List<PersonIntelModel> _rawResults = const [];
  List<PersonIntelModel> _results = const [];
  PersonIntelModel? _selectedPerson;
  TargetPin? _selectedPin;

  double _mapLat = 40.7569;
  double _mapLng = 30.3781;
  double _mapZoom = 7.0;

  List<TargetPin> _pins = const [
    TargetPin(
      id: 'tr_sakarya',
      title: 'SAKARYA // MERKEZ DÜĞÜM',
      subtitle: 'Aile Kayıt Düğümü • Aktif',
      locationLabel: 'Sakarya, Türkiye',
      lat: 40.7569,
      lng: 30.3781,
    ),
  ];

  String get activeEndpoint => _activeEndpoint;
  String get query => _query;
  String get queryType => _queryType;
  bool get includeAddress => _includeAddress;
  bool get familySearch => _familySearch;
  bool get ipSearchMode => _ipSearchMode;
  bool get wpSearchMode => _wpSearchMode;
  bool get warMode => _warMode;
  String get cityFilter => _cityFilter;
  String get districtFilter => _districtFilter;
  String get motherNameFilter => _motherNameFilter;
  String get fatherNameFilter => _fatherNameFilter;
  String get ageMode => _ageMode;
  int? get ageValue => _ageValue;
  bool get isScanning => _isScanning;
  bool get isExporting => _isExporting;
  bool get isSigningOut => _isSigningOut;
  String? get copiedTag => _copiedTag;
  String? get statusText => _statusText;
  String? get errorText => _errorText;
  String? get aiComment => _aiComment;
  IpLookupResult? get ipResult => _ipResult;
  WpLookupResult? get wpResult => _wpResult;
  List<PersonIntelModel> get results => List.unmodifiable(_results);
  PersonIntelModel? get selectedPerson => _selectedPerson;
  TargetPin? get selectedPin => _selectedPin;
  List<TargetPin> get pins => List.unmodifiable(_pins);
  double get mapLat => _mapLat;
  double get mapLng => _mapLng;
  double get mapZoom => _mapZoom;

  IntelFilterCriteria get _currentCriteria => IntelFilterCriteria(
    city: _cityFilter,
    district: _districtFilter,
    motherName: _motherNameFilter,
    fatherName: _fatherNameFilter,
    ageMode: _ageMode,
    ageValue: _ageValue,
  );

  String _resolveSearchModeLabel() {
    if (_ipSearchMode) return 'ip';
    if (_wpSearchMode) return 'wp';
    if (_familySearch) return 'family';
    if (_includeAddress) return 'address';
    return 'standard';
  }

  Map<String, dynamic> _buildActiveFiltersMap() {
    return {
      if (_cityFilter.trim().isNotEmpty) 'city': _cityFilter.trim(),
      if (_districtFilter.trim().isNotEmpty) 'district': _districtFilter.trim(),
      if (_motherNameFilter.trim().isNotEmpty)
        'motherName': _motherNameFilter.trim(),
      if (_fatherNameFilter.trim().isNotEmpty)
        'fatherName': _fatherNameFilter.trim(),
      if (_ageMode != 'none' && _ageValue != null) 'ageMode': _ageMode,
      if (_ageMode != 'none' && _ageValue != null) 'ageValue': _ageValue,
    };
  }

  Future<void> _logSearchSafely(String queryText, {String? modeOverride}) async {
    try {
      await _auditService.recordSearch(
        query: queryText,
        mode: modeOverride ?? _resolveSearchModeLabel(),
        filters: _buildActiveFiltersMap(),
      );
    } catch (e) {
      debugPrint('Search log error: $e');
    }
  }

  void _disableOtherModes({
    bool address = false,
    bool family = false,
    bool ip = false,
    bool wp = false,
  }) {
    _includeAddress = address;
    _familySearch = family;
    _ipSearchMode = ip;
    _wpSearchMode = wp;
  }

  void setWarMode(bool value) {
    _warMode = value;
    _statusText = value
        ? 'SAVAŞ MODU AKTİF // TÜM PANELLER AÇIK'
        : 'PEMBE BARIŞ MODU // DÜNYA DÖNÜYOR';
    notifyListeners();
  }

  void toggleWarMode() => setWarMode(!_warMode);

  void setIncludeAddress(bool value) {
    _disableOtherModes(address: value);
    _statusText = value
        ? 'ADRES MODU ON // ADRES İÇİN 11 HANELİ TC GİRİN'
        : 'ADRES MODU OFF // GENEL ARAMA AKTİF';
    notifyListeners();
  }

  void setFamilySearch(bool value) {
    _disableOtherModes(family: value);
    _statusText = value
        ? 'AİLE ARAMASI ON // SÜLALE İÇİN 11 HANELİ TC GİRİN'
        : 'AİLE ARAMASI OFF // STANDART SORGULAMA AKTİF';
    notifyListeners();
  }

  void setIpSearchMode(bool value) {
    _disableOtherModes(ip: value);
    _statusText = value
        ? 'IP ARAMA MODU ON // IP ADRESİ GİRİN'
        : 'IP ARAMA MODU OFF // STANDART SORGULAMA AKTİF';
    notifyListeners();
  }

  void setWpSearchMode(bool value) {
    _disableOtherModes(wp: value);
    _statusText = value
        ? 'WP SORGU MODU ON // TELEFON NUMARASI GİRİN'
        : 'WP SORGU MODU OFF // STANDART SORGULAMA AKTİF';
    notifyListeners();
  }

  void activateSearchMode({
    required bool enabled,
    required void Function(bool value) setter,
    required TextEditingController searchController,
    required FocusNode focusNode,
  }) {
    setter(enabled);
    if (enabled) {
      searchController.clear();
      updateQuery('');
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (focusNode.canRequestFocus) {
          focusNode.requestFocus();
        }
      });
    }
  }

  static bool _isHostStopped(String value) =>
      HostEndpointService.isHostStopped(value);

  static String buildSearchEndpointFromBase(String rawUrl) =>
      HostEndpointService.buildSearchEndpointFromBase(rawUrl);

  void _applyEndpointResolution(HostEndpointResolution? resolution) {
    if (resolution == null) return;
    _activeEndpoint = resolution.endpoint;
    _statusText = resolution.statusMessage;
    notifyListeners();
  }

  void updateEndpointUrl(String newBaseOrFullUrl) {
    _applyEndpointResolution(
      _endpointService.resolveManualUrl(
        newBaseOrFullUrl,
        _apiService,
        activeStatusPrefix: 'NGROK GÜNCELLENDİ',
      ),
    );
  }

  Future<void> syncEndpointFromHostJson() async {
    final resolution = await _endpointService.fetchRemoteEndpoint(_apiService);
    _applyEndpointResolution(resolution);
  }

  void applyNgrokEndpoint(String urlOrEmpty) {
    final trimmed = urlOrEmpty.trim();
    _applyEndpointResolution(
      _endpointService.resolveManualUrl(
        trimmed.isEmpty ? 'host stopped' : trimmed,
        _apiService,
        activeStatusPrefix: 'SORGULAMA URL HAZIR',
      ),
    );
  }

  void updateQuery(String value) {
    _query = value;
    notifyListeners();
  }

  Future<void> setCityFilter(String value) async {
    _cityFilter = value;
    await _reapplyLocalFilters();
  }

  Future<void> setDistrictFilter(String value) async {
    _districtFilter = value;
    await _reapplyLocalFilters();
  }

  Future<void> setMotherNameFilter(String value) async {
    _motherNameFilter = value;
    await _reapplyLocalFilters();
  }

  Future<void> setFatherNameFilter(String value) async {
    _fatherNameFilter = value;
    await _reapplyLocalFilters();
  }

  Future<void> setAgeFilter(String mode, int? value) async {
    _ageMode = mode;
    _ageValue = value;
    await _reapplyLocalFilters();
  }

  Future<void> updateAgeFilterFromText(String rawAge) async {
    if (_ageMode == 'none') {
      await setAgeFilter('none', null);
      return;
    }
    await setAgeFilter(_ageMode, int.tryParse(rawAge.trim()));
  }

  Future<void> clearExtraFilters() async {
    _cityFilter = '';
    _districtFilter = '';
    _motherNameFilter = '';
    _fatherNameFilter = '';
    _ageMode = 'none';
    _ageValue = null;
    await _reapplyLocalFilters();
  }

  Future<void> clearAllFiltersWithControllers({
    required TextEditingController ageController,
    required TextEditingController cityController,
    required TextEditingController districtController,
    required TextEditingController motherController,
    required TextEditingController fatherController,
  }) async {
    ageController.clear();
    cityController.clear();
    districtController.clear();
    motherController.clear();
    fatherController.clear();
    await clearExtraFilters();
  }

  Future<void> _reapplyLocalFilters() async {
    if (_rawResults.isNotEmpty) {
      await _applyFiltersAndFocus(_rawResults);
    }
    notifyListeners();
  }

  Future<void> selectPerson(PersonIntelModel? person) async {
    if (person == null) return;
    _selectedPerson = person;
    _aiComment = person.aiComment ?? _aiComment;
    await _focusMapOnPerson(
      person,
      zoom: _includeAddress && person.hasAddress ? 15.5 : 10.5,
    );
    final label = person.fullName.isNotEmpty ? person.fullName : person.tc;
    _statusText = 'HEDEF SEÇİLDİ // $label (${_results.length} KAYIT)';
    notifyListeners();
  }

  void selectPin(TargetPin? pin) {
    if (pin == null) return;
    _selectedPin = pin;
    _mapLat = pin.lat;
    _mapLng = pin.lng;
    _mapZoom = 12.0;
    if (pin.person != null) {
      _selectedPerson = pin.person;
    }
    _statusText = 'HEDEF KİLİTLENDİ // ${pin.title}';
    notifyListeners();
  }

  Future<void> _focusMapOnPerson(
      PersonIntelModel person, {
        double zoom = 11.0,
      }) async {
    final hasFullAddress = person.hasAddress && person.adres.trim().isNotEmpty;
    final coords = await _geoResolver.resolveForPerson(
      person,
      fallbackCityFilter: _cityFilter,
      defaultCoords: (_mapLat, _mapLng),
    );

    _mapLat = coords.$1;
    _mapLng = coords.$2;
    _mapZoom = hasFullAddress ? 15.5 : zoom;

    final locText = hasFullAddress
        ? person.adres.trim()
        : [person.nufusIlce, person.nufusIl]
        .where((e) => e.trim().isNotEmpty)
        .join(' / ');

    final pin = TargetPin(
      id: person.tc,
      title:
      '${person.fullName.isNotEmpty ? person.fullName : 'KAYIT'} (${person.tc})',
      subtitle: person.hasPhones
          ? 'GSM: ${person.telefonlar.join(', ')}'
          : 'Kayıt Birleştirildi',
      locationLabel: locText.isNotEmpty ? locText : 'Konum Bilgisi Yok',
      lat: _mapLat,
      lng: _mapLng,
      person: person,
    );

    _pins = [pin];
    _selectedPin = pin;
  }

  Future<void> _applyFiltersAndFocus(List<PersonIntelModel> rawList) async {
    final filtered = PersonIntelFilter.apply(rawList, _currentCriteria);
    _results = filtered;
    _selectedPerson = filtered.isNotEmpty ? filtered.first : null;
    if (_selectedPerson != null) {
      await _focusMapOnPerson(
        _selectedPerson!,
        zoom: _includeAddress && _selectedPerson!.hasAddress ? 15.5 : 10.5,
      );
    } else {
      _selectedPin = null;
    }
  }

  Future<bool> _ensureBackendReady() async {
    _isScanning = true;
    _statusText = 'HOST.JSON KONTROL EDİLİYOR...';
    notifyListeners();

    await syncEndpointFromHostJson();

    if (_activeEndpoint.trim().isEmpty ||
        _apiService.endpointUrl.trim().isEmpty) {
      _isScanning = false;
      _errorText = 'sistem aktif değil';
      _statusText = 'sistem aktif değil';
      notifyListeners();
      return false;
    }
    return true;
  }

  void submitSearch({
    required BuildContext context,
    required TextEditingController searchController,
  }) {
    final raw = searchController.text.trim();
    if (raw.toLowerCase() == 'sucukekmek') {
      searchController.clear();
      updateQuery('');
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => AdminPage(
            onNgrokResolved: applyNgrokEndpoint,
          ),
        ),
      );
      return;
    }
    triggerSearch(searchController.text);
  }

  Future<void> queryIp(String rawIp) async {
    final ip = rawIp.trim();
    _query = ip;
    _errorText = null;
    _ipResult = null;
    _wpResult = null;

    if (ip.isEmpty) {
      _statusText = 'UYARI // SORGULANACAK IP ADRESİNİ GİRİN';
      notifyListeners();
      return;
    }

    await _logSearchSafely(ip, modeOverride: 'ip');

    _isScanning = true;
    _statusText = 'IP KONUM & ISP SORGULANIYOR // $ip';
    notifyListeners();

    try {
      final uri = Uri.parse('http://ip-api.com/json/$ip?lang=tr');
      final res = await _httpClient.get(uri);
      if (res.statusCode != 200) {
        _errorText = 'IP servisi yanıt vermedi (${res.statusCode}).';
        _statusText = 'HATA // IP SORGUSU BAŞARISIZ';
        return;
      }

      final decoded = jsonDecode(res.body);
      if (decoded is! Map<String, dynamic>) {
        _errorText = 'Geçersiz IP yanıt formatı.';
        _statusText = 'HATA // GEÇERSİZ YANIT';
        return;
      }

      if (decoded['status']?.toString().toLowerCase() == 'fail') {
        _errorText = decoded['message']?.toString() ?? 'IP bilgisi bulunamadı.';
        _statusText = 'SONUÇ YOK // IP BULUNAMADI';
        return;
      }

      final parsed = IpLookupResult.fromJson(decoded, ip);
      _ipResult = parsed;
      _results = const [];
      _selectedPerson = null;

      if (parsed.lat != null && parsed.lon != null) {
        _mapLat = parsed.lat!;
        _mapLng = parsed.lon!;
        _mapZoom = 11.0;
        final locLabel = [parsed.city, parsed.regionName, parsed.country]
            .where((e) => e.trim().isNotEmpty)
            .join(', ');
        final pin = TargetPin(
          id: parsed.query,
          title: 'IP // ${parsed.query}',
          subtitle: parsed.isp.isNotEmpty ? parsed.isp : 'IP Hedefi',
          locationLabel: locLabel.isNotEmpty ? locLabel : parsed.query,
          lat: _mapLat,
          lng: _mapLng,
        );
        _pins = [pin];
        _selectedPin = pin;
      }

      _statusText = 'TAMAMLANDI // IP: ${parsed.query}';
    } catch (e) {
      _errorText = e.toString();
      _statusText = 'HATA // ${e.toString()}';
    } finally {
      _isScanning = false;
      notifyListeners();
    }
  }

  Future<void> queryWp(String rawPhone) async {
    final phoneClean = rawPhone.trim().replaceAll(RegExp(r'\s+'), '');
    _query = phoneClean;
    _errorText = null;
    _wpResult = null;
    _ipResult = null;

    if (phoneClean.isEmpty) {
      _statusText = 'UYARI // WP SORGUSU İÇİN TELEFON NUMARASI GİRİN';
      notifyListeners();
      return;
    }

    if (!await _ensureBackendReady()) return;

    await _logSearchSafely(phoneClean, modeOverride: 'wp');

    _statusText = 'WHATSAPP BİLGİLERİ SORGULANIYOR // $phoneClean';
    notifyListeners();

    try {
      final resp = await _apiService.search(phoneClean, wpSearch: true);

      if (!resp.ok || resp.wpData == null || resp.wpData!.isEmpty) {
        _errorText = resp.error ?? 'WP kaydı bulunamadı.';
        _statusText = 'SONUÇ YOK // WP KAYDI BULUNAMADI';
        return;
      }

      _wpResult = WpLookupResult.fromMap(resp.wpData!, phoneClean);
      _results = const [];
      _selectedPerson = null;
      _statusText = 'TAMAMLANDI // WP: ${_wpResult!.phone}';
    } catch (e) {
      _errorText = e.toString();
      _statusText = 'HATA // ${e.toString()}';
    } finally {
      _isScanning = false;
      notifyListeners();
    }
  }

  Future<void> triggerSearch(String rawInput) async {
    final trimmed = rawInput.trim();
    if (_ipSearchMode) {
      await queryIp(trimmed);
      return;
    }
    if (_wpSearchMode) {
      await queryWp(trimmed);
      return;
    }

    _query = trimmed;
    _errorText = null;
    _ipResult = null;
    _wpResult = null;

    if (trimmed.isEmpty) {
      _statusText = _includeAddress
          ? 'UYARI // ADRES İÇİN 11 HANELİ TC GİRİN'
          : 'UYARI // İSİM, SOYİSİM, TC VEYA TELEFON GİRİN';
      notifyListeners();
      return;
    }

    final isTc11 = RegExp(r'^\d{11}$').hasMatch(trimmed);
    if (_includeAddress && !isTc11) {
      _statusText = 'UYARI // ADRES SORGUSU İÇİN 11 HANELİ TC GİRİN';
      notifyListeners();
      return;
    }
    if (_familySearch && !isTc11) {
      _statusText = 'UYARI // AİLE ARAMASI İÇİN 11 HANELİ TC GİRİN';
      notifyListeners();
      return;
    }

    if (!await _ensureBackendReady()) return;

    await _logSearchSafely(trimmed);

    _statusText = _familySearch
        ? 'SÜLALE / AİLE AĞACI TARANIYOR // TC: $trimmed'
        : (_includeAddress
        ? 'ADRES / SEÇMEN TARANIYOR // TC: $trimmed'
        : 'ŞİFRELİ TÜNEL TARANIYOR // "$trimmed"');
    notifyListeners();

    try {
      final resp = await _apiService.search(
        trimmed,
        includeAddress: _includeAddress,
        familySearch: _familySearch,
        city: _cityFilter,
        district: _districtFilter,
        motherName: _motherNameFilter,
        fatherName: _fatherNameFilter,
        ageExact: _ageMode == 'exact' ? _ageValue : null,
        ageMax: _ageMode == 'under' ? _ageValue : null,
        ageMin: _ageMode == 'over' ? _ageValue : null,
      );

      if (!resp.ok) {
        _errorText = resp.error ?? 'Sorgu başarısız oldu.';
        _statusText = 'HATA // SORGULAMA TAMAMLANAMADI';
        return;
      }

      _queryType = resp.queryType;
      _aiComment = resp.aiComment;
      _rawResults = resp.records;
      await _applyFiltersAndFocus(_rawResults);

      _statusText = _results.isNotEmpty
          ? 'TAMAMLANDI // ${_results.length} KAYIT (${resp.queryType.toUpperCase()})'
          : 'SONUÇ YOK // FİLTRELERE UYAN KAYIT BULUNAMADI';
    } catch (e) {
      _errorText = e.toString();
      _statusText = 'HATA // ${e.toString()}';
    } finally {
      _isScanning = false;
      notifyListeners();
    }
  }

  Future<void> signOut(
      WidgetRef ref, {
        required void Function(String message) onNotify,
      }) async {
    if (_isSigningOut) return;
    _isSigningOut = true;
    notifyListeners();
    try {
      await _authSession.secureSignOut(ref);
    } catch (e, st) {
      debugPrint('SignOut error: $e\n$st');
      onNotify('Çıkış sırasında bir sorun oluştu.');
    } finally {
      _isSigningOut = false;
      notifyListeners();
    }
  }

  Future<void> copyText(
      String label,
      String text, {
        required void Function(String message) onNotify,
      }) async {
    final clean = text.trim();
    if (clean.isEmpty || clean == '-') return;
    await Clipboard.setData(ClipboardData(text: clean));
    _copiedTag = label;
    notifyListeners();
    onNotify('$label kopyalandı');
    Future.delayed(const Duration(seconds: 2), () {
      if (_copiedTag == label) {
        _copiedTag = null;
        notifyListeners();
      }
    });
  }

  Future<void> copyAllPersonDetails(
      PersonIntelModel person, {
        required void Function(String message) onNotify,
      }) async {
    await copyText(
      'TÜM BİLGİLER',
      PersonExportHelper.buildAllPersonCopyText(
        person,
        includeFamilyRelation: _familySearch,
      ),
      onNotify: onNotify,
    );
  }

  Future<void> downloadPersonCardImage(
      PersonIntelModel person, {
        required GlobalKey exportCardKey,
        required void Function(String message) onNotify,
      }) async {
    if (_isExporting) return;
    _isExporting = true;
    notifyListeners();
    try {
      final savedName = await PersonExportHelper.exportCardAsPng(
        exportCardKey: exportCardKey,
        person: person,
      );
      if (savedName != null) {
        onNotify('$savedName indirildi');
      }
    } catch (e) {
      onNotify('İndirme hatası: $e');
    } finally {
      _isExporting = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _apiService.dispose();
    _httpClient.close();
    _geoResolver.dispose();
    _endpointService.dispose();
    super.dispose();
  }
}