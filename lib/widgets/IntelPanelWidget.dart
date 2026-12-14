import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../model/PersonIntelModel/PersonIntelModel.dart';
import '../viewModel/home/HomePageViewModel.dart';

class IntelPanelWidget extends StatefulWidget {
  final HomePageViewModel vm;
  final GlobalKey exportCardKey;
  final bool isExporting;
  final String? copiedTag;
  final Future<void> Function(String label, String value) onCopy;
  final Future<void> Function(PersonIntelModel person) onCopyAll;
  final Future<void> Function(PersonIntelModel person) onDownloadImage;
  final VoidCallback onClose;

  const IntelPanelWidget({
    super.key,
    required this.vm,
    required this.exportCardKey,
    required this.isExporting,
    required this.copiedTag,
    required this.onCopy,
    required this.onCopyAll,
    required this.onDownloadImage,
    required this.onClose,
  });

  @override
  State<IntelPanelWidget> createState() => _IntelPanelWidgetState();
}

class _IntelPanelWidgetState extends State<IntelPanelWidget> {
  static const int _pageSize = 10;

  int _visibleCount = _pageSize;
  String _lastQuerySignature = '';

  @override
  void didUpdateWidget(covariant IntelPanelWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    final currentSig =
        '${widget.vm.query}_${widget.vm.results.length}_${widget.vm.results.isNotEmpty ? widget.vm.results.first.tc : ''}';
    if (currentSig != _lastQuerySignature) {
      _lastQuerySignature = currentSig;
      _visibleCount = _pageSize;
    }
  }

  int? _calculateAge(String birthDateStr) {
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
    final now = DateTime.now();
    int age = now.year - dob.year;
    if (now.month < dob.month ||
        (now.month == dob.month && now.day < dob.day)) {
      age--;
    }
    return age >= 0 ? age : null;
  }

  String _buildCandidateMeta(PersonIntelModel item) {
    final originParts = [
      item.nufusIl.trim(),
      item.nufusIlce.trim(),
    ].where((e) => e.isNotEmpty).toList();
    final origin = originParts.isNotEmpty
        ? originParts.join(' / ')
        : item.dogumYeri.trim();

    final age = _calculateAge(item.dogumTarihi);

    final parts = <String>[
      if (origin.isNotEmpty) origin,
      if (age != null) '$age yaş',
    ];

    return parts.join(' • ');
  }

  Widget _buildWpPhotoCard(
      String rawPic,
      Color border,
      Color muted,
      Color neon,
      ) {
    final trimmed = rawPic.trim();
    if (trimmed.isEmpty ||
        trimmed.toLowerCase() == 'resim yok' ||
        trimmed.toLowerCase() == 'no data') {
      return Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: const Color(0xFF040E08),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: border),
        ),
        child: Text(
          'Profil fotoğrafı yok',
          style: TextStyle(color: muted, fontSize: 12),
        ),
      );
    }

    Widget mediaWidget;
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      mediaWidget = Image.network(
        trimmed,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => const Text(
          'Fotoğraf yüklenemedi',
          style: TextStyle(color: Color(0xFFFF453A), fontSize: 12),
        ),
      );
    } else {
      try {
        final cleaned =
        trimmed.contains(',') ? trimmed.split(',').last.trim() : trimmed;
        final bytes = base64Decode(cleaned);
        mediaWidget = Image.memory(
          bytes,
          fit: BoxFit.cover,
        );
      } catch (_) {
        mediaWidget = const Text(
          'Fotoğraf çözümlenemedi',
          style: TextStyle(color: Color(0xFFFF453A), fontSize: 12),
        );
      }
    }

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFF040E08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: neon.withValues(alpha: 0.4)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: mediaWidget,
      ),
    );
  }

  void _showNextBatch(int totalCount) {
    setState(() {
      _visibleCount = math.min(_visibleCount + _pageSize, totalCount);
    });
  }

  void _collapseList() {
    setState(() {
      _visibleCount = _pageSize;
    });
  }

  @override
  Widget build(BuildContext context) {
    const neon = Color(0xFF00FF6A);
    const muted = Color(0xFF7BB891);
    const panelBg = Color(0xFF07140D);
    const border = Color(0xFF173E28);
    const alertRed = Color(0xFFFF453A);

    final person = widget.vm.selectedPerson;
    final allResults = widget.vm.results;
    final shownCount = math.min(_visibleCount, allResults.length);
    final visibleCandidates = allResults.take(shownCount).toList();
    final remainingCount = allResults.length - shownCount;
    final nextStepCount = math.min(_pageSize, remainingCount);

    return Container(
      decoration: BoxDecoration(
        color: panelBg.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: neon.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF040E08),
              borderRadius:
              const BorderRadius.vertical(top: Radius.circular(13)),
              border: Border(bottom: BorderSide(color: border)),
            ),
            child: Row(
              children: [
                const Icon(Icons.badge_outlined, color: neon, size: 17),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    allResults.length > 1
                        ? 'BULUNAN KİŞİLER ($shownCount / ${allResults.length})'
                        : 'HEDEF BİLGİLERİ',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFFE9FFF2),
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: widget.onClose,
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                  icon: const Icon(Icons.close, color: muted, size: 16),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (widget.vm.errorText != null &&
                      widget.vm.errorText!.trim().isNotEmpty)
                    Container(
                      padding: const EdgeInsets.all(10),
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                        color: alertRed.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: alertRed.withValues(alpha: 0.65)),
                      ),
                      child: Text(
                        widget.vm.errorText!,
                        style: const TextStyle(color: alertRed, fontSize: 12),
                      ),
                    ),
                  if (allResults.length > 1) ...[
                    Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF040E08),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.people_outline,
                                  size: 14, color: neon),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  '$shownCount / ${allResults.length} kişi gösteriliyor • detay için bas',
                                  style: const TextStyle(
                                    color: muted,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              if (remainingCount > 0)
                                InkWell(
                                  onTap: () => _showNextBatch(allResults.length),
                                  child: Text(
                                    '+$nextStepCount DAHA',
                                    style: const TextStyle(
                                      color: neon,
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                )
                              else if (allResults.length > _pageSize)
                                InkWell(
                                  onTap: _collapseList,
                                  child: const Text(
                                    'DARALT',
                                    style: TextStyle(
                                      color: neon,
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          ...List.generate(visibleCandidates.length, (index) {
                            final item = visibleCandidates[index];
                            final selected = person?.tc == item.tc;
                            final meta = _buildCandidateMeta(item);

                            return Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Material(
                                color: selected
                                    ? neon.withValues(alpha: 0.14)
                                    : const Color(0xFF07140D),
                                borderRadius: BorderRadius.circular(8),
                                child: InkWell(
                                  onTap: () => widget.vm.selectPerson(item),
                                  borderRadius: BorderRadius.circular(8),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 9,
                                      vertical: 7,
                                    ),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: selected ? neon : border,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          selected
                                              ? Icons.radio_button_checked
                                              : Icons.person_outline,
                                          size: 15,
                                          color: selected ? neon : muted,
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                item.fullName.isNotEmpty
                                                    ? '${index + 1}. ${item.fullName}'
                                                    : '${index + 1}. ${item.tc}',
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  color: selected
                                                      ? const Color(0xFFE9FFF2)
                                                      : const Color(0xFFC8EBD5),
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                              if (meta.isNotEmpty)
                                                Text(
                                                  meta,
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    color: muted,
                                                    fontSize: 10.5,
                                                  ),
                                                ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }),
                          if (remainingCount > 0)
                            Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: OutlinedButton.icon(
                                onPressed: () =>
                                    _showNextBatch(allResults.length),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: neon,
                                  side: BorderSide(
                                    color: neon.withValues(alpha: 0.45),
                                  ),
                                  padding:
                                  const EdgeInsets.symmetric(vertical: 7),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                icon: const Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  size: 16,
                                ),
                                label: Text(
                                  'DAHA FAZLA (+$nextStepCount KİŞİ • KALAN: $remainingCount)',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            )
                          else if (allResults.length > _pageSize)
                            Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: OutlinedButton.icon(
                                onPressed: _collapseList,
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: muted,
                                  side: BorderSide(color: border),
                                  padding:
                                  const EdgeInsets.symmetric(vertical: 7),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                icon: const Icon(
                                  Icons.keyboard_arrow_up_rounded,
                                  size: 16,
                                ),
                                label: const Text(
                                  'LİSTEYİ DARALT (İLK 10)',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                  if (widget.vm.ipResult != null) ...[
                    _CopyableRow(
                      label: 'ÜLKE',
                      value: widget.vm.ipResult!.country,
                      copied: widget.copiedTag == 'ÜLKE',
                      onTap: () =>
                          widget.onCopy('ÜLKE', widget.vm.ipResult!.country),
                      border: border,
                      muted: muted,
                      neon: neon,
                    ),
                    _CopyableRow(
                      label: 'BÖLGE',
                      value: widget.vm.ipResult!.regionName,
                      copied: widget.copiedTag == 'BÖLGE',
                      onTap: () => widget.onCopy(
                          'BÖLGE', widget.vm.ipResult!.regionName),
                      border: border,
                      muted: muted,
                      neon: neon,
                    ),
                    _CopyableRow(
                      label: 'ŞEHİR',
                      value: widget.vm.ipResult!.city,
                      copied: widget.copiedTag == 'ŞEHİR',
                      onTap: () =>
                          widget.onCopy('ŞEHİR', widget.vm.ipResult!.city),
                      border: border,
                      muted: muted,
                      neon: neon,
                    ),
                    _CopyableRow(
                      label: 'ÜLKE KODU',
                      value: widget.vm.ipResult!.countryCode,
                      copied: widget.copiedTag == 'ÜLKE KODU',
                      onTap: () => widget.onCopy(
                          'ÜLKE KODU', widget.vm.ipResult!.countryCode),
                      border: border,
                      muted: muted,
                      neon: neon,
                    ),
                    _CopyableRow(
                      label: 'PLAKA / BÖLGE KODU',
                      value: widget.vm.ipResult!.region,
                      copied: widget.copiedTag == 'PLAKA / BÖLGE KODU',
                      onTap: () => widget.onCopy(
                          'PLAKA / BÖLGE KODU', widget.vm.ipResult!.region),
                      border: border,
                      muted: muted,
                      neon: neon,
                    ),
                    _CopyableRow(
                      label: 'ZIP',
                      value: widget.vm.ipResult!.zip,
                      copied: widget.copiedTag == 'ZIP',
                      onTap: () =>
                          widget.onCopy('ZIP', widget.vm.ipResult!.zip),
                      border: border,
                      muted: muted,
                      neon: neon,
                    ),
                    _CopyableRow(
                      label: 'LAT / LON',
                      value: [
                        if (widget.vm.ipResult!.lat != null)
                          widget.vm.ipResult!.lat.toString(),
                        if (widget.vm.ipResult!.lon != null)
                          widget.vm.ipResult!.lon.toString(),
                      ].join(' , '),
                      copied: widget.copiedTag == 'LAT / LON',
                      onTap: () => widget.onCopy(
                        'LAT / LON',
                        '${widget.vm.ipResult!.lat ?? ''}, ${widget.vm.ipResult!.lon ?? ''}',
                      ),
                      border: border,
                      muted: muted,
                      neon: neon,
                    ),
                    _CopyableRow(
                      label: 'ZAMAN DİLİMİ',
                      value: widget.vm.ipResult!.timezone,
                      copied: widget.copiedTag == 'ZAMAN DİLİMİ',
                      onTap: () => widget.onCopy(
                          'ZAMAN DİLİMİ', widget.vm.ipResult!.timezone),
                      border: border,
                      muted: muted,
                      neon: neon,
                    ),
                    _CopyableRow(
                      label: 'ISP',
                      value: widget.vm.ipResult!.isp,
                      copied: widget.copiedTag == 'ISP',
                      onTap: () =>
                          widget.onCopy('ISP', widget.vm.ipResult!.isp),
                      border: border,
                      muted: muted,
                      neon: neon,
                    ),
                    _CopyableRow(
                      label: 'SORGU (IP)',
                      value: widget.vm.ipResult!.query,
                      copied: widget.copiedTag == 'SORGU (IP)',
                      onTap: () => widget.onCopy(
                          'SORGU (IP)', widget.vm.ipResult!.query),
                      border: border,
                      muted: muted,
                      neon: neon,
                    ),
                  ] else if (widget.vm.wpResult != null) ...[
                    _CopyableRow(
                      label: 'BİLGİ / HAKKINDA',
                      value: widget.vm.wpResult!.about,
                      copied: widget.copiedTag == 'BİLGİ / HAKKINDA',
                      onTap: () => widget.onCopy(
                          'BİLGİ / HAKKINDA', widget.vm.wpResult!.about),
                      border: border,
                      muted: muted,
                      neon: neon,
                    ),
                    _CopyableRow(
                      label: 'ÜLKE KODU',
                      value: widget.vm.wpResult!.countryCode,
                      copied: widget.copiedTag == 'ÜLKE KODU',
                      onTap: () => widget.onCopy(
                          'ÜLKE KODU', widget.vm.wpResult!.countryCode),
                      border: border,
                      muted: muted,
                      neon: neon,
                    ),
                    _CopyableRow(
                      label: 'TELEFON',
                      value: widget.vm.wpResult!.phone,
                      copied: widget.copiedTag == 'TELEFON',
                      onTap: () => widget.onCopy(
                          'TELEFON', widget.vm.wpResult!.phone),
                      border: border,
                      muted: muted,
                      neon: neon,
                    ),
                    const SizedBox(height: 6),
                    _buildWpPhotoCard(
                        widget.vm.wpResult!.profilePic, border, muted, neon),
                  ] else if (person == null)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: Text(
                        'Arama yapıldığında kayıt bilgileri burada listelenir ve tek tıkla kopyalanabilir.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: muted, fontSize: 12),
                      ),
                    )
                  else ...[
                      Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: neon.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                          border:
                          Border.all(color: neon.withValues(alpha: 0.35)),
                        ),
                        child: Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.verified_user,
                                    size: 14, color: neon),
                                const SizedBox(width: 6),
                                Text(
                                  person.fullName.isNotEmpty
                                      ? person.fullName
                                      : person.tc,
                                  style: const TextStyle(
                                    color: neon,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                            TextButton.icon(
                              onPressed: () => widget.onCopyAll(person),
                              style: TextButton.styleFrom(
                                foregroundColor: neon,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 3,
                                ),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              icon: const Icon(Icons.copy_all, size: 13),
                              label: const Text(
                                'TÜMÜNÜ KOPYALA',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            TextButton.icon(
                              onPressed: widget.isExporting
                                  ? null
                                  : () => widget.onDownloadImage(person),
                              style: TextButton.styleFrom(
                                foregroundColor: neon,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 3,
                                ),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              icon: widget.isExporting
                                  ? const SizedBox(
                                width: 12,
                                height: 12,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: neon,
                                ),
                              )
                                  : const Icon(Icons.download_rounded, size: 13),
                              label: Text(
                                widget.isExporting ? 'İNDİRİLİYOR' : 'İNDİR',
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      RepaintBoundary(
                        key: widget.exportCardKey,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: panelBg,
                            borderRadius: BorderRadius.circular(12),
                            border:
                            Border.all(color: neon.withValues(alpha: 0.3)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _CopyableRow(
                                label: 'AD SOYAD',
                                value: person.fullName,
                                copied: widget.copiedTag == 'AD SOYAD',
                                onTap: () =>
                                    widget.onCopy('AD SOYAD', person.fullName),
                                border: border,
                                muted: muted,
                                neon: neon,
                              ),
                              if (widget.vm.familySearch &&
                                  person.yakini.trim().isNotEmpty)
                                _CopyableRow(
                                  label: 'Yakını',
                                  value: person.yakini,
                                  copied: widget.copiedTag == 'Yakını',
                                  onTap: () =>
                                      widget.onCopy('Yakını', person.yakini),
                                  border: border,
                                  muted: muted,
                                  neon: neon,
                                ),
                              _CopyableRow(
                                label: 'TC KİMLİK',
                                value: person.tc,
                                copied: widget.copiedTag == 'TC KİMLİK',
                                onTap: () =>
                                    widget.onCopy('TC KİMLİK', person.tc),
                                border: border,
                                muted: muted,
                                neon: neon,
                              ),
                              _CopyableRow(
                                label: 'DOĞUM / YER',
                                value: [person.dogumTarihi, person.dogumYeri]
                                    .where((e) => e.trim().isNotEmpty)
                                    .join(' • '),
                                copied: widget.copiedTag == 'DOĞUM / YER',
                                onTap: () => widget.onCopy(
                                  'DOĞUM / YER',
                                  [person.dogumTarihi, person.dogumYeri]
                                      .where((e) => e.trim().isNotEmpty)
                                      .join(' '),
                                ),
                                border: border,
                                muted: muted,
                                neon: neon,
                              ),
                              _CopyableRow(
                                label: 'NÜFUS / UYRUK',
                                value: [
                                  [person.nufusIl, person.nufusIlce]
                                      .where((e) => e.trim().isNotEmpty)
                                      .join(' / '),
                                  person.uyruk,
                                  person.cinsiyet,
                                ].where((e) => e.trim().isNotEmpty).join(' • '),
                                copied: widget.copiedTag == 'NÜFUS / UYRUK',
                                onTap: () => widget.onCopy(
                                  'NÜFUS / UYRUK',
                                  [
                                    person.nufusIl,
                                    person.nufusIlce,
                                    person.uyruk
                                  ]
                                      .where((e) => e.trim().isNotEmpty)
                                      .join(' '),
                                ),
                                border: border,
                                muted: muted,
                                neon: neon,
                              ),
                              _CopyableRow(
                                label: 'ANNE ADI',
                                value: person.anneAdi,
                                copied: widget.copiedTag == 'ANNE ADI',
                                onTap: () =>
                                    widget.onCopy('ANNE ADI', person.anneAdi),
                                border: border,
                                muted: muted,
                                neon: neon,
                              ),
                              _CopyableRow(
                                label: 'ANNE TC',
                                value: person.anneTc,
                                copied: widget.copiedTag == 'ANNE TC',
                                onTap: () =>
                                    widget.onCopy('ANNE TC', person.anneTc),
                                border: border,
                                muted: muted,
                                neon: neon,
                              ),
                              _CopyableRow(
                                label: 'BABA ADI',
                                value: person.babaAdi,
                                copied: widget.copiedTag == 'BABA ADI',
                                onTap: () =>
                                    widget.onCopy('BABA ADI', person.babaAdi),
                                border: border,
                                muted: muted,
                                neon: neon,
                              ),
                              _CopyableRow(
                                label: 'BABA TC',
                                value: person.babaTc,
                                copied: widget.copiedTag == 'BABA TC',
                                onTap: () =>
                                    widget.onCopy('BABA TC', person.babaTc),
                                border: border,
                                muted: muted,
                                neon: neon,
                              ),
                              _CopyableRow(
                                label: 'TELEFON (GSM)',
                                value: person.hasPhones
                                    ? person.telefonlar.join(', ')
                                    : '',
                                copied: widget.copiedTag == 'TELEFON (GSM)',
                                onTap: () => widget.onCopy(
                                  'TELEFON (GSM)',
                                  person.telefonlar.join(', '),
                                ),
                                border: border,
                                muted: muted,
                                neon: neon,
                              ),
                              _CopyableRow(
                                label: 'ADRES',
                                value: person.adres,
                                copied: widget.copiedTag == 'ADRES',
                                onTap: () =>
                                    widget.onCopy('ADRES', person.adres),
                                border: border,
                                muted: muted,
                                neon: neon,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CopyableRow extends StatelessWidget {
  final String label;
  final String value;
  final bool copied;
  final VoidCallback onTap;
  final Color border;
  final Color muted;
  final Color neon;

  const _CopyableRow({
    required this.label,
    required this.value,
    required this.copied,
    required this.onTap,
    required this.border,
    required this.muted,
    required this.neon,
  });

  @override
  Widget build(BuildContext context) {
    final display = value.trim().isEmpty ? '-' : value.trim();
    final hasVal = value.trim().isNotEmpty;

    return Container(
      margin: const EdgeInsets.only(bottom: 7),
      decoration: BoxDecoration(
        color: const Color(0xFF040E08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: copied ? neon : border),
      ),
      child: InkWell(
        onTap: hasVal ? onTap : null,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        color: muted,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      display,
                      style: const TextStyle(
                        color: Color(0xFFE8FFF1),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              if (hasVal) ...[
                const SizedBox(width: 8),
                Icon(
                  copied ? Icons.check : Icons.copy_rounded,
                  size: 16,
                  color: copied ? neon : muted,
                ),
              ],
            ],
          ),
        ),
      ),

    );
  }
}