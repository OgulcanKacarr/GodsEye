import 'package:flutter/material.dart';

import '../model/PersonIntelModel/PersonIntelModel.dart';

class IntelResultPanel extends StatefulWidget {
  final List<PersonIntelModel> results;
  final PersonIntelModel? selectedPerson;
  final String? aiComment;
  final String? errorText;
  final ValueChanged<PersonIntelModel> onSelectPerson;

  const IntelResultPanel({
    super.key,
    required this.results,
    required this.selectedPerson,
    required this.onSelectPerson,
    this.aiComment,
    this.errorText,
  });

  @override
  State<IntelResultPanel> createState() => _IntelResultPanelState();
}

class _IntelResultPanelState extends State<IntelResultPanel> {
  bool _showAllList = true;

  @override
  Widget build(BuildContext context) {
    const neon = Color(0xFF00FF6A);
    const muted = Color(0xFF7BB891);
    const panelBg = Color(0xFF07140D);
    const border = Color(0xFF173E28);
    const alertRed = Color(0xFFFF453A);

    if (widget.errorText != null && widget.errorText!.trim().isNotEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: alertRed.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: alertRed.withValues(alpha: 0.7)),
        ),
        child: Row(
          children: [
            const Icon(Icons.warning_amber_rounded, color: alertRed, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                widget.errorText!,
                style: const TextStyle(color: alertRed, fontSize: 12.5),
              ),
            ),
          ],
        ),
      );
    }

    final person = widget.selectedPerson;
    if (person == null) {
      return const SizedBox.shrink();
    }

    final activeAiComment = person.aiComment ?? widget.aiComment;
    final totalCount = widget.results.length;
    final selectedIndex =
    widget.results.indexWhere((item) => item.tc == person.tc);

    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(maxHeight: 420),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: panelBg.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: neon.withValues(alpha: 0.45)),
        boxShadow: [
          BoxShadow(
            color: neon.withValues(alpha: 0.14),
            blurRadius: 18,
          ),
        ],
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Toplam eşleşme sayacı ve çoklu kayıt görünümü
            if (totalCount > 1) ...[
              Row(
                children: [
                  Container(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                    decoration: BoxDecoration(
                      color: neon.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: neon.withValues(alpha: 0.55)),
                    ),
                    child: Text(
                      '$totalCount KAYIT EŞLEŞTİ • ${selectedIndex >= 0 ? selectedIndex + 1 : 1}/$totalCount',
                      style: const TextStyle(
                        color: neon,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ),
                  const Spacer(),
                  InkWell(
                    onTap: () => setState(() => _showAllList = !_showAllList),
                    borderRadius: BorderRadius.circular(6),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 3,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _showAllList
                                ? Icons.view_carousel_outlined
                                : Icons.format_list_bulleted,
                            color: muted,
                            size: 15,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _showAllList ? 'LİSTEYİ GİZLE' : 'TÜM LİSTEYİ GÖSTER',
                            style: const TextStyle(
                              color: muted,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Yatay hızlı seçim çubuğu
              SizedBox(
                height: 34,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: totalCount,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final item = widget.results[index];
                    final isSelected = item.tc == person.tc;
                    final label = item.fullName.isNotEmpty
                        ? '${index + 1}. ${item.fullName} (${item.tc})'
                        : '${index + 1}. ${item.tc}';

                    return ChoiceChip(
                      selected: isSelected,
                      onSelected: (_) => widget.onSelectPerson(item),
                      label: Text(
                        label,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: isSelected ? const Color(0xFF031108) : neon,
                        ),
                      ),
                      selectedColor: neon,
                      backgroundColor: const Color(0xFF040E08),
                      side: BorderSide(color: neon.withValues(alpha: 0.5)),
                    );
                  },
                ),
              ),

              // Çoklu eşleşme özet listesi (tek tıkla seçilebilir)
              if (_showAllList) ...[
                const SizedBox(height: 8),
                Container(
                  constraints: const BoxConstraints(maxHeight: 118),
                  decoration: BoxDecoration(
                    color: const Color(0xFF040E08),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: border),
                  ),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: totalCount,
                    separatorBuilder: (_, __) => Divider(
                      height: 1,
                      color: border.withValues(alpha: 0.6),
                    ),
                    itemBuilder: (context, index) {
                      final item = widget.results[index];
                      final isSelected = item.tc == person.tc;
                      final meta = [
                        'TC: ${item.tc}',
                        if (item.nufusIl.isNotEmpty || item.nufusIlce.isNotEmpty)
                          [item.nufusIlce, item.nufusIl]
                              .where((e) => e.trim().isNotEmpty)
                              .join('/'),
                        if (item.hasPhones) item.telefonlar.first,
                      ].join(' • ');

                      return ListTile(
                        dense: true,
                        visualDensity: VisualDensity.compact,
                        onTap: () => widget.onSelectPerson(item),
                        tileColor: isSelected
                            ? neon.withValues(alpha: 0.12)
                            : Colors.transparent,
                        leading: Icon(
                          isSelected
                              ? Icons.radio_button_checked
                              : Icons.radio_button_unchecked,
                          size: 16,
                          color: isSelected ? neon : muted,
                        ),
                        title: Text(
                          item.fullName.isNotEmpty
                              ? item.fullName
                              : 'İSİM KAYDI YOK',
                          style: TextStyle(
                            color: isSelected
                                ? const Color(0xFFE9FFF2)
                                : const Color(0xFFC8EBD5),
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        subtitle: Text(
                          meta,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: muted,
                            fontSize: 11,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
              const SizedBox(height: 12),
            ],

            // Seçili kişi başlık satırı
            Row(
              children: [
                const Icon(Icons.person_search, color: neon, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    person.fullName.isNotEmpty
                        ? person.fullName
                        : 'İSİM KAYDI YOK',
                    style: const TextStyle(
                      color: Color(0xFFE9FFF2),
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                    color: neon.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: neon.withValues(alpha: 0.45)),
                  ),
                  child: Text(
                    'TC: ${person.tc}',
                    style: const TextStyle(
                      color: neon,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Birleşik veri alanları
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: [
                _InfoTile(
                  icon: Icons.cake_outlined,
                  label: 'DOĞUM',
                  value: [person.dogumTarihi, person.dogumYeri]
                      .where((e) => e.isNotEmpty)
                      .join(' • '),
                  border: border,
                  muted: muted,
                ),
                _InfoTile(
                  icon: Icons.location_city_outlined,
                  label: 'NÜFUS / UYRUK',
                  value: [
                    [person.nufusIl, person.nufusIlce]
                        .where((e) => e.isNotEmpty)
                        .join('/'),
                    person.uyruk,
                    person.cinsiyet,
                  ].where((e) => e.isNotEmpty).join(' • '),
                  border: border,
                  muted: muted,
                ),
                _InfoTile(
                  icon: Icons.family_restroom_outlined,
                  label: 'ANNE / BABA',
                  value: [
                    if (person.anneAdi.isNotEmpty)
                      'Anne: ${person.anneAdi}${person.anneTc.isNotEmpty ? ' (${person.anneTc})' : ''}',
                    if (person.babaAdi.isNotEmpty)
                      'Baba: ${person.babaAdi}${person.babaTc.isNotEmpty ? ' (${person.babaTc})' : ''}',
                  ].join(' | '),
                  border: border,
                  muted: muted,
                ),
                _InfoTile(
                  icon: Icons.phone_android_outlined,
                  label: 'TELEFON (GSM)',
                  value: person.hasPhones
                      ? person.telefonlar.join(', ')
                      : 'Kayıtlı GSM yok',
                  border: border,
                  muted: muted,
                  highlight: person.hasPhones,
                ),
                _InfoTile(
                  icon: Icons.pin_drop_outlined,
                  label: 'ADRES KAYDI',
                  value: person.hasAddress
                      ? '${person.adres}${person.adresId.isNotEmpty ? ' [ID: ${person.adresId}]' : ''}'
                      : 'Adres tiki kapalı veya kayıt yok',
                  border: border,
                  muted: muted,
                  highlight: person.hasAddress,
                ),
                if (person.hasSchoolNo ||
                    person.hasVesika ||
                    person.engel.isNotEmpty)
                  _InfoTile(
                    icon: Icons.badge_outlined,
                    label: 'E-OKUL / VESİKA / DURUM',
                    value: [
                      if (person.hasSchoolNo) 'Okul No: ${person.okulNo}',
                      if (person.hasVesika) 'Vesika: ${person.vesikaRef}',
                      if (person.engel.isNotEmpty) 'Engel: ${person.engel}',
                    ].join(' • '),
                    border: border,
                    muted: muted,
                  ),
              ],
            ),

            // Yerel AI yorum kartı
            if (activeAiComment != null &&
                activeAiComment.trim().isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: const Color(0xFF041009),
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(color: neon.withValues(alpha: 0.35)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.auto_awesome, color: neon, size: 15),
                        SizedBox(width: 6),
                        Text(
                          'YEREL YAPAY ZEKA YORUMU',
                          style: TextStyle(
                            color: neon,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      activeAiComment.trim(),
                      style: const TextStyle(
                        color: Color(0xFFD8FBE5),
                        fontSize: 12.5,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color border;
  final Color muted;
  final bool highlight;

  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.border,
    required this.muted,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    final displayValue = value.trim().isEmpty ? '-' : value.trim();
    const neon = Color(0xFF00FF6A);

    return Container(
      constraints: const BoxConstraints(minWidth: 230, maxWidth: 360),
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
      decoration: BoxDecoration(
        color: const Color(0xFF040E08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: highlight ? neon.withValues(alpha: 0.45) : border,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 16,
            color: highlight ? neon : muted,
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: muted,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  displayValue,
                  style: const TextStyle(
                    color: Color(0xFFE4FFEF),
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}