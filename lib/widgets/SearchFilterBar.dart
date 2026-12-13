import 'package:flutter/material.dart';

import '../viewModel/home/HomePageViewModel.dart';

class SearchFilterBar extends StatefulWidget {
  final HomePageViewModel vm;
  final TextEditingController ageController;
  final TextEditingController cityController;
  final TextEditingController districtController;
  final TextEditingController motherController;
  final TextEditingController fatherController;
  final ValueChanged<bool> onToggleAddress;
  final ValueChanged<bool> onToggleFamily;
  final ValueChanged<bool> onToggleIpSearch;
  final ValueChanged<bool> onToggleWpSearch;
  final VoidCallback onAgeChanged;
  final VoidCallback onSearchSubmit;
  final VoidCallback onClearFilters;

  const SearchFilterBar({
    super.key,
    required this.vm,
    required this.ageController,
    required this.cityController,
    required this.districtController,
    required this.motherController,
    required this.fatherController,
    required this.onToggleAddress,
    required this.onToggleFamily,
    required this.onToggleIpSearch,
    required this.onToggleWpSearch,
    required this.onAgeChanged,
    required this.onSearchSubmit,
    required this.onClearFilters,
  });

  @override
  State<SearchFilterBar> createState() => _SearchFilterBarState();
}

class _SearchFilterBarState extends State<SearchFilterBar> {
  bool _filtersExpanded = false;

  int get _activeFilterCount {
    var count = 0;
    if (widget.vm.ageMode != 'none' && widget.vm.ageValue != null) count++;
    if (widget.vm.cityFilter.trim().isNotEmpty) count++;
    if (widget.vm.districtFilter.trim().isNotEmpty) count++;
    if (widget.vm.motherNameFilter.trim().isNotEmpty) count++;
    if (widget.vm.fatherNameFilter.trim().isNotEmpty) count++;
    return count;
  }

  @override
  Widget build(BuildContext context) {
    const neon = Color(0xFF00FF6A);
    const muted = Color(0xFF7BB891);
    const panelBg = Color(0xFF07140D);
    const border = Color(0xFF173E28);

    final vm = widget.vm;
    final activeCount = _activeFilterCount;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _ModeChip(
                label: vm.includeAddress ? 'ADRES (TC)' : 'ADRES',
                icon: Icons.home_work_outlined,
                active: vm.includeAddress,
                onTap: () => widget.onToggleAddress(!vm.includeAddress),
                neon: neon,
                muted: muted,
                panelBg: panelBg,
                border: border,
              ),
              const SizedBox(width: 6),
              _ModeChip(
                label: 'AİLE',
                icon: Icons.family_restroom_outlined,
                active: vm.familySearch,
                onTap: () => widget.onToggleFamily(!vm.familySearch),
                neon: neon,
                muted: muted,
                panelBg: panelBg,
                border: border,
              ),
              const SizedBox(width: 6),
              _ModeChip(
                label: 'IP BUL',
                icon: Icons.public_outlined,
                active: vm.ipSearchMode,
                onTap: () => widget.onToggleIpSearch(!vm.ipSearchMode),
                neon: neon,
                muted: muted,
                panelBg: panelBg,
                border: border,
              ),
              const SizedBox(width: 6),
              _ModeChip(
                label: 'WP SORGU',
                icon: Icons.chat_bubble_outline_rounded,
                active: vm.wpSearchMode,
                onTap: () => widget.onToggleWpSearch(!vm.wpSearchMode),
                neon: neon,
                muted: muted,
                panelBg: panelBg,
                border: border,
              ),
              const SizedBox(width: 6),
              _ModeChip(
                label: activeCount > 0 ? 'FİLTRE ($activeCount)' : 'FİLTRE',
                icon: Icons.tune_rounded,
                active: _filtersExpanded || activeCount > 0,
                onTap: () => setState(() => _filtersExpanded = !_filtersExpanded),
                neon: neon,
                muted: muted,
                panelBg: panelBg,
                border: border,
              ),
              if (activeCount > 0) ...[
                const SizedBox(width: 4),
                TextButton(
                  onPressed: widget.onClearFilters,
                  style: TextButton.styleFrom(
                    foregroundColor: neon,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text(
                    'SIFIRLA',
                    style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ],
          ),
        ),
        if (_filtersExpanded) ...[
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: panelBg.withValues(alpha: 0.85),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: border),
            ),
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Container(
                  height: 30,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF040E08),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: border),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: vm.ageMode,
                      isDense: true,
                      dropdownColor: panelBg,
                      style: const TextStyle(
                        color: Color(0xFFE8FFF1),
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                      items: const [
                        DropdownMenuItem(value: 'none', child: Text('Yaş: Tümü')),
                        DropdownMenuItem(value: 'exact', child: Text('Yaş =')),
                        DropdownMenuItem(value: 'under', child: Text('Yaş <')),
                        DropdownMenuItem(value: 'over', child: Text('Yaş >')),
                      ],
                      onChanged: (mode) {
                        if (mode == null) return;
                        vm.setAgeFilter(
                          mode,
                          mode == 'none'
                              ? null
                              : int.tryParse(widget.ageController.text.trim()),
                        );
                      },
                    ),
                  ),
                ),
                if (vm.ageMode != 'none')
                  SizedBox(
                    width: 68,
                    child: _FilterInputBox(
                      controller: widget.ageController,
                      hintText: 'Yaş',
                      keyboardType: TextInputType.number,
                      onChanged: (_) => widget.onAgeChanged(),
                      onSubmitted: (_) => widget.onSearchSubmit(),
                      border: border,
                      muted: muted,
                    ),
                  ),
                SizedBox(
                  width: 105,
                  child: _FilterInputBox(
                    controller: widget.cityController,
                    hintText: 'İl',
                    onChanged: vm.setCityFilter,
                    onSubmitted: (_) => widget.onSearchSubmit(),
                    border: border,
                    muted: muted,
                  ),
                ),
                SizedBox(
                  width: 105,
                  child: _FilterInputBox(
                    controller: widget.districtController,
                    hintText: 'İlçe',
                    onChanged: vm.setDistrictFilter,
                    onSubmitted: (_) => widget.onSearchSubmit(),
                    border: border,
                    muted: muted,
                  ),
                ),
                SizedBox(
                  width: 112,
                  child: _FilterInputBox(
                    controller: widget.motherController,
                    hintText: 'Anne Adı',
                    onChanged: vm.setMotherNameFilter,
                    onSubmitted: (_) => widget.onSearchSubmit(),
                    border: border,
                    muted: muted,
                  ),
                ),
                SizedBox(
                  width: 112,
                  child: _FilterInputBox(
                    controller: widget.fatherController,
                    hintText: 'Baba Adı',
                    onChanged: vm.setFatherNameFilter,
                    onSubmitted: (_) => widget.onSearchSubmit(),
                    border: border,
                    muted: muted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _ModeChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;
  final Color neon;
  final Color muted;
  final Color panelBg;
  final Color border;

  const _ModeChip({
    required this.label,
    required this.icon,
    required this.active,
    required this.onTap,
    required this.neon,
    required this.muted,
    required this.panelBg,
    required this.border,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: active ? neon.withValues(alpha: 0.16) : panelBg,
      borderRadius: BorderRadius.circular(9),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(9),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(9),
            border: Border.all(
              color: active ? neon.withValues(alpha: 0.75) : border,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 14, color: active ? neon : muted),
              const SizedBox(width: 5),
              Text(
                label,
                style: TextStyle(
                  color: active ? neon : muted,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilterInputBox extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final TextInputType keyboardType;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;
  final Color border;
  final Color muted;

  const _FilterInputBox({
    required this.controller,
    required this.hintText,
    this.keyboardType = TextInputType.text,
    required this.onChanged,
    required this.onSubmitted,
    required this.border,
    required this.muted,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 30,
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF040E08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: border),
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        style: const TextStyle(color: Color(0xFFE8FFF1), fontSize: 11.5),
        decoration: InputDecoration(
          border: InputBorder.none,
          isDense: true,
          contentPadding: EdgeInsets.zero,
          hintText: hintText,
          hintStyle: TextStyle(color: muted, fontSize: 11),
        ),
      ),
    );
  }
}