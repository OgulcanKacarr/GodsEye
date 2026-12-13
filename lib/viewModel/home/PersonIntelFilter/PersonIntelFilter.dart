
import '../../../model/PersonIntelModel/PersonIntelModel.dart';

class IntelFilterCriteria {
  final String city;
  final String district;
  final String motherName;
  final String fatherName;
  final String ageMode; // 'none' | 'exact' | 'under' | 'over'
  final int? ageValue;

  const IntelFilterCriteria({
    this.city = '',
    this.district = '',
    this.motherName = '',
    this.fatherName = '',
    this.ageMode = 'none',
    this.ageValue,
  });

  bool matches(PersonIntelModel person, {DateTime? now}) {
    if (!_matchesAge(person, now: now ?? DateTime.now())) {
      return false;
    }

    final cityQ = PersonIntelFilter.normalizeTr(city);
    if (cityQ.isNotEmpty) {
      final ilNorm = PersonIntelFilter.normalizeTr(person.nufusIl);
      final adresNorm = PersonIntelFilter.normalizeTr(person.adres);
      if (!ilNorm.contains(cityQ) && !adresNorm.contains(cityQ)) {
        return false;
      }
    }

    final distQ = PersonIntelFilter.normalizeTr(district);
    if (distQ.isNotEmpty) {
      final ilceNorm = PersonIntelFilter.normalizeTr(person.nufusIlce);
      final adresNorm = PersonIntelFilter.normalizeTr(person.adres);
      if (!ilceNorm.contains(distQ) && !adresNorm.contains(distQ)) {
        return false;
      }
    }

    final motherQ = PersonIntelFilter.normalizeTr(motherName);
    if (motherQ.isNotEmpty &&
        !PersonIntelFilter.normalizeTr(person.anneAdi).contains(motherQ)) {
      return false;
    }

    final fatherQ = PersonIntelFilter.normalizeTr(fatherName);
    if (fatherQ.isNotEmpty &&
        !PersonIntelFilter.normalizeTr(person.babaAdi).contains(fatherQ)) {
      return false;
    }

    return true;
  }

  bool _matchesAge(PersonIntelModel person, {required DateTime now}) {
    if (ageMode == 'none' || ageValue == null) return true;
    final age = PersonIntelFilter.calculateAge(person.dogumTarihi, now: now);
    if (age == null) return false;

    switch (ageMode) {
      case 'exact':
        return age == ageValue;
      case 'under':
        return age < ageValue!;
      case 'over':
        return age > ageValue!;
      default:
        return true;
    }
  }
}

class PersonIntelFilter {
  const PersonIntelFilter._();

  static String normalizeTr(String input) {
    return input
        .trim()
        .toUpperCase()
        .replaceAll('İ', 'I')
        .replaceAll('Ğ', 'G')
        .replaceAll('Ü', 'U')
        .replaceAll('Ş', 'S')
        .replaceAll('Ö', 'O')
        .replaceAll('Ç', 'C');
  }

  static int? calculateAge(String birthDateStr, {DateTime? now}) {
    final trimmed = birthDateStr.trim();
    if (trimmed.isEmpty) return null;

    DateTime? dob;
    final isoMatch =
    RegExp(r'^(\d{4})[-/.](\d{1,2})[-/.](\d{1,2})').firstMatch(trimmed);
    if (isoMatch != null) {
      final y = int.tryParse(isoMatch.group(1)!);
      final m = int.tryParse(isoMatch.group(2)!);
      final d = int.tryParse(isoMatch.group(3)!);
      if (y != null && m != null && d != null) {
        dob = DateTime(y, m, d);
      }
    } else {
      final trMatch =
      RegExp(r'^(\d{1,2})[./-](\d{1,2})[./-](\d{4})').firstMatch(trimmed);
      if (trMatch != null) {
        final d = int.tryParse(trMatch.group(1)!);
        final m = int.tryParse(trMatch.group(2)!);
        final y = int.tryParse(trMatch.group(3)!);
        if (y != null && m != null && d != null) {
          dob = DateTime(y, m, d);
        }
      } else {
        final yearOnly = RegExp(r'\b(19\d{2}|20\d{2})\b').firstMatch(trimmed);
        if (yearOnly != null) {
          final y = int.tryParse(yearOnly.group(1)!);
          if (y != null) dob = DateTime(y, 1, 1);
        }
      }
    }

    if (dob == null) return null;
    final refDate = now ?? DateTime.now();
    int age = refDate.year - dob.year;
    if (refDate.month < dob.month ||
        (refDate.month == dob.month && refDate.day < dob.day)) {
      age--;
    }
    return age >= 0 ? age : null;
  }

  static List<PersonIntelModel> apply(
      List<PersonIntelModel> rawList,
      IntelFilterCriteria criteria,
      ) {
    return rawList.where((p) => criteria.matches(p)).toList();
  }
}