import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../services/SearchAuditService.dart';
import '../../viewModel/admin/AdminPageViewModel.dart';

class AdminPage extends ConsumerStatefulWidget {
  final ValueChanged<String>? onNgrokResolved;

  const AdminPage({
    super.key,
    this.onNgrokResolved,
  });

  @override
  ConsumerState<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends ConsumerState<AdminPage>
    with SingleTickerProviderStateMixin {
  static const _neon = Color(0xFF00FF6A);
  static const _bg = Color(0xFF030A06);
  static const _panelBg = Color(0xFF07140D);
  static const _border = Color(0xFF173E28);

  late final AdminPageViewModel _vm;
  late final TabController _tabController;
  late final TextEditingController _searchCtrl;
  late final TextEditingController _logSearchCtrl;

  @override
  void initState() {
    super.initState();
    _vm = AdminPageViewModel();
    _searchCtrl = TextEditingController();
    _logSearchCtrl = TextEditingController();
    _tabController = TabController(
      length: AdminSectionTab.values.length,
      vsync: this,
    )..addListener(() {
      if (!_tabController.indexIsChanging) {
        _vm.selectTab(AdminSectionTab.values[_tabController.index]);
      }
    });
    _vm.fetchInstagramSubmissions();
    _vm.fetchAllSearchLogs();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchCtrl.dispose();
    _logSearchCtrl.dispose();
    _vm.dispose();
    super.dispose();
  }

  Future<void> _onFetchButtonPressed() async {
    final endpoint = await _vm.fetchAndApplyNgrok();
    if (!mounted) return;
    if (endpoint != null) {
      widget.onNgrokResolved?.call(endpoint);
    }
  }

  Future<void> _copy(String label, String value) async {
    if (value.trim().isEmpty) return;
    await Clipboard.setData(ClipboardData(text: value.trim()));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(milliseconds: 1100),
          content: Text('$label kopyalandı'),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: const Color(0xFF040E08),
        foregroundColor: const Color(0xFFE9FFF2),
        title: const Text('ADMIN // KONTROL MERKEZİ'),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: _neon,
          labelColor: _neon,
          unselectedLabelColor: const Color(0xFF88C49E),
          tabs: AdminSectionTab.values
              .map(
                (tab) => Tab(
              icon: Icon(tab.icon, size: 18),
              text: tab.label,
            ),
          )
              .toList(),
        ),
      ),
      body: SafeArea(
        child: AnimatedBuilder(
          animation: _vm,
          builder: (context, _) {
            return TabBarView(
              controller: _tabController,
              children: [
                _buildHostTab(),
                _buildInstagramTab(),
                _buildSearchLogsTab(),
                _buildModulesTab(),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildHostTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ElevatedButton.icon(
          onPressed: _vm.isLoading ? null : _onFetchButtonPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: _neon,
            foregroundColor: const Color(0xFF031108),
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
          icon: const Icon(Icons.cloud_download),
          label: Text(
            _vm.isLoading ? 'ÇEKİLİYOR...' : 'GITHUB\'DAN NGROK ÇEK',
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: _panelBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Değer: ${_vm.ngrokValue.isEmpty ? "-" : _vm.ngrokValue}',
                style: const TextStyle(color: Color(0xFFE8FFF1), fontSize: 13),
              ),
              if (_vm.statusText != null) ...[
                const SizedBox(height: 8),
                Text(
                  _vm.statusText!,
                  style: TextStyle(
                    color: _vm.statusText == 'sistem aktif değil'
                        ? const Color(0xFFFF453A)
                        : _neon,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
              if (_vm.errorText != null) ...[
                const SizedBox(height: 8),
                Text(
                  _vm.errorText!,
                  style: const TextStyle(
                    color: Color(0xFFFF453A),
                    fontSize: 13,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInstagramTab() {
    final records = _vm.igRecords;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _searchCtrl,
                onChanged: _vm.updateIgSearchQuery,
                style: const TextStyle(color: Color(0xFFE8FFF1), fontSize: 13),
                decoration: InputDecoration(
                  hintText: 'Hedef, kullanıcı adı veya şifre ara...',
                  hintStyle: const TextStyle(
                    color: Color(0xFF7EC89B),
                    fontSize: 12,
                  ),
                  prefixIcon: const Icon(Icons.search_rounded, color: _neon),
                  suffixIcon: _vm.igSearchQuery.isNotEmpty
                      ? IconButton(
                    icon: const Icon(Icons.clear_rounded, color: _neon),
                    onPressed: () {
                      _searchCtrl.clear();
                      _vm.updateIgSearchQuery('');
                    },
                  )
                      : null,
                  filled: true,
                  fillColor: _panelBg,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: _border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: _neon),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              onPressed:
              _vm.isLoadingIgRecords ? null : _vm.fetchInstagramSubmissions,
              icon: const Icon(Icons.refresh_rounded, color: _neon),
              tooltip: 'Yenile',
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            FilterChip(
              label: const Text('Sadece 2FA Açık'),
              selected: _vm.onlyTwoFactor,
              onSelected: _vm.toggleOnlyTwoFactor,
              selectedColor: _neon.withOpacity(0.22),
              checkmarkColor: _neon,
              labelStyle: TextStyle(
                color: _vm.onlyTwoFactor ? _neon : const Color(0xFFB7F5CE),
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
              backgroundColor: _panelBg,
              side: const BorderSide(color: _border),
            ),
            const Spacer(),
            Text(
              'Toplam: ${records.length}',
              style: const TextStyle(
                color: _neon,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (_vm.isLoadingIgRecords)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: CircularProgressIndicator(color: _neon),
            ),
          )
        else if (_vm.igErrorText != null)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _panelBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFFF453A)),
            ),
            child: Text(
              _vm.igErrorText!,
              style: const TextStyle(color: Color(0xFFFF453A), fontSize: 13),
            ),
          )
        else if (records.isEmpty)
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: _panelBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: _border),
              ),
              child: const Text(
                'Filtreye uygun kayıt bulunamadı.',
                style: TextStyle(color: Color(0xFFB7F5CE), fontSize: 13),
              ),
            )
          else
            ...records.map(_buildInstagramCard),
      ],
    );
  }

  Widget _buildSearchLogsTab() {
    final logs = _vm.searchLogs;
    const modes = ['all', 'standard', 'address', 'family', 'ip', 'wp'];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _logSearchCtrl,
                onChanged: _vm.updateLogSearchQuery,
                style: const TextStyle(color: Color(0xFFE8FFF1), fontSize: 13),
                decoration: InputDecoration(
                  hintText: 'Kullanıcı (email/UID) veya sorgu ara...',
                  hintStyle: const TextStyle(
                    color: Color(0xFF7EC89B),
                    fontSize: 12,
                  ),
                  prefixIcon: const Icon(Icons.search_rounded, color: _neon),
                  suffixIcon: _vm.logSearchQuery.isNotEmpty
                      ? IconButton(
                    icon: const Icon(Icons.clear_rounded, color: _neon),
                    onPressed: () {
                      _logSearchCtrl.clear();
                      _vm.updateLogSearchQuery('');
                    },
                  )
                      : null,
                  filled: true,
                  fillColor: _panelBg,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: _border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: _neon),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              onPressed:
              _vm.isLoadingSearchLogs ? null : _vm.fetchAllSearchLogs,
              icon: const Icon(Icons.refresh_rounded, color: _neon),
              tooltip: 'Yenile',
            ),
          ],
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: modes.map((mode) {
              final selected = _vm.selectedLogMode == mode;
              return Padding(
                padding: const EdgeInsets.only(right: 6),
                child: ChoiceChip(
                  label: Text(mode.toUpperCase()),
                  selected: selected,
                  onSelected: (_) => _vm.selectLogMode(mode),
                  selectedColor: _neon.withOpacity(0.22),
                  labelStyle: TextStyle(
                    color: selected ? _neon : const Color(0xFFB7F5CE),
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                  backgroundColor: _panelBg,
                  side: const BorderSide(color: _border),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerRight,
          child: Text(
            'Kayıt: ${logs.length}',
            style: const TextStyle(
              color: _neon,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 8),
        if (_vm.isLoadingSearchLogs)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: CircularProgressIndicator(color: _neon),
            ),
          )
        else if (_vm.searchLogsErrorText != null)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _panelBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFFF453A)),
            ),
            child: Text(
              _vm.searchLogsErrorText!,
              style: const TextStyle(color: Color(0xFFFF453A), fontSize: 13),
            ),
          )
        else if (logs.isEmpty)
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: _panelBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: _border),
              ),
              child: const Text(
                'Henüz sorgu kaydı bulunamadı.',
                style: TextStyle(color: Color(0xFFB7F5CE), fontSize: 13),
              ),
            )
          else
            ...logs.map(_buildSearchLogCard),
      ],
    );
  }

  Widget _buildSearchLogCard(UserSearchLog log) {
    final who = log.email.isNotEmpty
        ? log.email
        : (log.displayName.isNotEmpty ? log.displayName : log.uid);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _panelBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Sorgu: ${log.query}',
                  style: const TextStyle(
                    color: _neon,
                    fontWeight: FontWeight.bold,
                    fontSize: 13.5,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: _neon.withOpacity(0.14),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  log.mode.toUpperCase(),
                  style: const TextStyle(
                    color: _neon,
                    fontSize: 10.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton(
                onPressed: () => _copy('Sorgu', log.query),
                icon: const Icon(Icons.copy_rounded, size: 16, color: _neon),
                constraints: const BoxConstraints(),
                padding: const EdgeInsets.only(left: 8, right: 4),
                tooltip: 'Sorguyu Kopyala',
              ),
              IconButton(
                onPressed: () => _vm.deleteSearchLog(log.id),
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  color: Color(0xFFFF453A),
                  size: 19,
                ),
                constraints: const BoxConstraints(),
                padding: const EdgeInsets.all(4),
                tooltip: 'Kaydı Sil',
              ),
            ],
          ),
          const SizedBox(height: 6),
          _infoRow(label: 'Yapan Kullanıcı', value: who),
          if (log.uid.isNotEmpty && who != log.uid)
            _infoRow(label: 'UID', value: log.uid),
          if (log.filters.isNotEmpty)
            _infoRow(label: 'Filtreler', value: log.filters.toString()),
          if (log.createdAt != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                'Tarih: ${log.createdAt}',
                style: const TextStyle(color: Color(0xFF7EC89B), fontSize: 11.5),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildInstagramCard(AdminInstagramRecord item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _panelBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Hedef: @${item.targetUsername}',
                  style: const TextStyle(
                    color: _neon,
                    fontWeight: FontWeight.bold,
                    fontSize: 13.5,
                  ),
                ),
              ),
              DropdownButton<String>(
                value: const [
                  'queued_for_test',
                  'two_factor_submitted',
                  'in_progress',
                  'completed',
                  'failed',
                ].contains(item.status)
                    ? item.status
                    : 'queued_for_test',
                dropdownColor: _panelBg,
                style: const TextStyle(color: Color(0xFFE8FFF1), fontSize: 11.5),
                underline: const SizedBox.shrink(),
                items: const [
                  DropdownMenuItem(
                    value: 'queued_for_test',
                    child: Text('queued_for_test'),
                  ),
                  DropdownMenuItem(
                    value: 'two_factor_submitted',
                    child: Text('two_factor_submitted'),
                  ),
                  DropdownMenuItem(
                    value: 'in_progress',
                    child: Text('in_progress'),
                  ),
                  DropdownMenuItem(
                    value: 'completed',
                    child: Text('completed'),
                  ),
                  DropdownMenuItem(
                    value: 'failed',
                    child: Text('failed'),
                  ),
                ],
                onChanged: (val) {
                  if (val != null) {
                    _vm.updateInstagramStatus(item.id, val);
                  }
                },
              ),
              IconButton(
                onPressed: () => _vm.deleteInstagramRecord(item.id),
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  color: Color(0xFFFF453A),
                  size: 20,
                ),
                tooltip: 'Kaydı Sil',
              ),
            ],
          ),
          const SizedBox(height: 6),
          _infoRow(
            label: 'Kendi Kullanıcı Adı',
            value: item.operatorUsername,
            onCopy: () => _copy('Kullanıcı Adı', item.operatorUsername),
          ),
          _infoRow(
            label: 'Şifre (Görünür)',
            value: item.password.isEmpty ? '-' : item.password,
            highlight: true,
            onCopy: item.password.isEmpty
                ? null
                : () => _copy('Şifre', item.password),
          ),
          _infoRow(
            label: '2FA Durumu',
            value: item.twoFactorEnabled ? 'AÇIK' : 'KAPALI',
          ),
          if (item.twoFactorEnabled)
            _infoRow(
              label: '2FA Kodu (Görünür)',
              value:
              item.twoFactorCode.isEmpty ? 'Henüz girilmedi' : item.twoFactorCode,
              highlight: item.twoFactorCode.isNotEmpty,
              onCopy: item.twoFactorCode.isEmpty
                  ? null
                  : () => _copy('2FA Kodu', item.twoFactorCode),
            ),
          if (item.createdAt != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                'Tarih: ${item.createdAt}',
                style: const TextStyle(color: Color(0xFF7EC89B), fontSize: 11.5),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildModulesTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: _panelBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _border),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'GENİŞLETİLEBİLİR MODÜL ALANI',
                style: TextStyle(
                  color: _neon,
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Yeni araçlar, kuyruk monitörleri veya log ekranları eklendiğinde bu sekme altyapısı üzerinden bağımsız kart/sayfa olarak bağlanabilir.',
                style: TextStyle(
                  color: Color(0xFFB7F5CE),
                  fontSize: 12.5,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _infoRow({
    required String label,
    required String value,
    bool highlight = false,
    VoidCallback? onCopy,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(
            child: RichText(
              text: TextSpan(
                style: const TextStyle(fontSize: 12.5, color: Color(0xFFE8FFF1)),
                children: [
                  TextSpan(
                    text: '$label: ',
                    style: const TextStyle(color: Color(0xFF9AD9B2)),
                  ),
                  TextSpan(
                    text: value,
                    style: TextStyle(
                      color: highlight ? _neon : const Color(0xFFE8FFF1),
                      fontWeight: highlight ? FontWeight.bold : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (onCopy != null)
            IconButton(
              onPressed: onCopy,
              icon: const Icon(Icons.copy_rounded, size: 16, color: _neon),
              constraints: const BoxConstraints(),
              padding: const EdgeInsets.all(4),
              tooltip: '$label Kopyala',
            ),
        ],
      ),
    );
  }
}