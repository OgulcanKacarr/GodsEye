class PersonIntelModel {
  final String tc;
  final String ad;
  final String soyad;
  final String yakini;
  final String dogumTarihi;
  final String dogumYeri;
  final String cinsiyet;
  final String uyruk;
  final String nufusIl;
  final String nufusIlce;
  final String anneAdi;
  final String anneTc;
  final String babaAdi;
  final String babaTc;
  final List<String> telefonlar;
  final String adres;
  final String adresId;
  final String okulNo;
  final String vesikaRef;
  final String engel;
  final String? aiComment;

  // Harita koordinatları (PHP veya il/ilçe çözümlemesinden gelebilir)
  final double? latitude;
  final double? longitude;

  const PersonIntelModel({
    required this.tc,
    required this.ad,
    required this.soyad,
    this.dogumTarihi = '',
    this.dogumYeri = '',
    this.cinsiyet = '',
    this.uyruk = '',
    this.yakini = '',
    this.nufusIl = '',
    this.nufusIlce = '',
    this.anneAdi = '',
    this.anneTc = '',
    this.babaAdi = '',
    this.babaTc = '',
    this.telefonlar = const [],
    this.adres = '',
    this.adresId = '',
    this.okulNo = '',
    this.vesikaRef = '',
    this.engel = '',
    this.aiComment,
    this.latitude,
    this.longitude,
  });

  String get fullName => '$ad $soyad'.trim();

  bool get hasAddress => adres.trim().isNotEmpty;
  bool get hasPhones => telefonlar.isNotEmpty;
  bool get hasSchoolNo => okulNo.trim().isNotEmpty;
  bool get hasVesika => vesikaRef.trim().isNotEmpty;
  bool get hasCoordinates => latitude != null && longitude != null;

  factory PersonIntelModel.fromJson(Map<String, dynamic> json) {
    final rawPhones = json['telefonlar'] ?? json['phones'];

    final List<String> parsedPhones = [];
    if (rawPhones is List) {
      for (final item in rawPhones) {
        final val = item?.toString().trim() ?? '';
        if (val.isNotEmpty && !parsedPhones.contains(val)) {
          parsedPhones.add(val);
        }
      }
    } else if (rawPhones is String && rawPhones.trim().isNotEmpty) {
      parsedPhones.addAll(
        rawPhones
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty),
      );
    }

    double? parseCoord(dynamic v) {
      if (v == null) return null;
      if (v is num) return v.toDouble();
      return double.tryParse(v.toString().replaceAll(',', '.'));
    }

    return PersonIntelModel(
      tc: (json['tc'] ?? json['TC'] ?? '').toString().trim(),
      ad: (json['ad'] ?? json['ADI'] ?? '').toString().trim(),
      yakini: (json['yakini'] ?? '').toString().trim(),
      soyad: (json['soyad'] ?? json['SOYADI'] ?? '').toString().trim(),
      dogumTarihi:
      (json['dogum_tarihi'] ?? json['DOGUMTARIHI'] ?? json['DOĞUMTARİHİ'] ?? '')
          .toString()
          .trim(),
      dogumYeri: (json['dogum_yeri'] ?? json['DOĞUMYERİ'] ?? '')
          .toString()
          .trim(),
      cinsiyet: (json['cinsiyet'] ?? json['CİNSİYETİ'] ?? '').toString().trim(),
      uyruk: (json['uyruk'] ?? json['UYRUK'] ?? '').toString().trim(),
      nufusIl: (json['nufus_il'] ?? json['NUFUSIL'] ?? json['NUFUSILI'] ?? '')
          .toString()
          .trim(),
      nufusIlce:
      (json['nufus_ilce'] ?? json['NUFUSILCE'] ?? json['NUFUSILCESI'] ?? '')
          .toString()
          .trim(),
      anneAdi: (json['anne_adi'] ?? json['ANNEADI'] ?? json['ANAADI'] ?? '')
          .toString()
          .trim(),
      anneTc: (json['anne_tc'] ?? json['ANNETC'] ?? '').toString().trim(),
      babaAdi: (json['baba_adi'] ?? json['BABAADI'] ?? '').toString().trim(),
      babaTc: (json['baba_tc'] ?? json['BABATC'] ?? '').toString().trim(),
      telefonlar: parsedPhones,
      adres: (json['adres'] ?? json['ADRES'] ?? '').toString().trim(),
      adresId: (json['adres_id'] ?? json['ADRESID'] ?? '').toString().trim(),
      okulNo: (json['okul_no'] ?? json['no'] ?? '').toString().trim(),
      vesikaRef: (json['vesika'] ?? '').toString().trim(),
      engel: (json['engel'] ?? json['ENGEL'] ?? '').toString().trim(),
      aiComment: json['ai_comment']?.toString().trim(),
      latitude: parseCoord(json['lat'] ?? json['latitude']),
      longitude: parseCoord(json['lng'] ?? json['longitude']),
    );
  }
}