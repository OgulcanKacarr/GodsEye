import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:latlong2/latlong.dart';

import '../../viewModel/InstagramTabController/InstagramTabController.dart';
import '../../viewModel/home/HomePageViewModel.dart';

import '../../widgets/GodsEyeSearchBar.dart';
import '../../widgets/HomeTopBar.dart';

import '../../widgets/InstagramIntelPanelWidget/InstagramIntelPanelWidget.dart';
import '../../widgets/IntelMapWidget.dart';
import '../../widgets/IntelPanelWidget.dart';
import '../../widgets/PeaceGlobeWidget.dart';
import '../../widgets/SearchFilterBar.dart';

final homePageViewModelProvider =
ChangeNotifierProvider.autoDispose<HomePageViewModel>(
      (ref) => HomePageViewModel(),
);

class HomePage extends ConsumerStatefulWidget {
  final HomePageViewModel? viewModel;

  const HomePage({super.key, this.viewModel});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage>
    with SingleTickerProviderStateMixin {
  late final HomePageViewModel _vm;
  late final InstagramTabController _instagramController;
  late final bool _ownsVm;
  late final AnimationController _globeController;
  late final TextEditingController _searchController;
  late final TextEditingController _ageController;
  late final TextEditingController _cityController;
  late final TextEditingController _districtController;
  late final TextEditingController _motherController;
  late final TextEditingController _fatherController;
  late final FocusNode _searchFocusNode;
  late final MapController _mapController;
  final GlobalKey _exportCardKey = GlobalKey();

  bool _drawerOpen = true;
  double _lastLat = 0;
  double _lastLng = 0;
  double _lastZoom = 0;

  @override
  void initState() {
    super.initState();
    _ownsVm = widget.viewModel == null;
    _vm = widget.viewModel ?? HomePageViewModel();
    _instagramController = InstagramTabController();
    _globeController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 14),
    )..repeat();

    _searchController = TextEditingController(text: _vm.query);
    _ageController = TextEditingController(text: _vm.ageValue?.toString() ?? '');
    _cityController = TextEditingController(text: _vm.cityFilter);
    _districtController = TextEditingController(text: _vm.districtFilter);
    _motherController = TextEditingController(text: _vm.motherNameFilter);
    _fatherController = TextEditingController(text: _vm.fatherNameFilter);
    _searchFocusNode = FocusNode();
    _mapController = MapController();

    _lastLat = _vm.mapLat;
    _lastLng = _vm.mapLng;
    _lastZoom = _vm.mapZoom;
    _vm.addListener(_onVmChanged);
  }

  void _onVmChanged() {
    if (!mounted) return;
    if (_vm.results.isNotEmpty && !_drawerOpen) {
      setState(() => _drawerOpen = true);
    }
    if (_vm.warMode &&
        (_vm.mapLat != _lastLat ||
            _vm.mapLng != _lastLng ||
            _vm.mapZoom != _lastZoom)) {
      _lastLat = _vm.mapLat;
      _lastLng = _vm.mapLng;
      _lastZoom = _vm.mapZoom;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !_vm.warMode) return;
        try {
          _mapController.move(LatLng(_vm.mapLat, _vm.mapLng), _vm.mapZoom);
        } catch (_) {}
      });
    }
  }

  @override
  void dispose() {
    _vm.removeListener(_onVmChanged);
    _instagramController.dispose();
    _globeController.dispose();
    _searchController.dispose();
    _ageController.dispose();
    _cityController.dispose();
    _districtController.dispose();
    _motherController.dispose();
    _fatherController.dispose();
    _searchFocusNode.dispose();
    _mapController.dispose();
    if (_ownsVm) {
      _vm.dispose();
    }
    super.dispose();
  }

  void _showSnack(String message) {
    if (!mounted) return;
    final isPeace = !_vm.warMode;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(milliseconds: 1600),
          behavior: SnackBarBehavior.floating,
          backgroundColor:
          isPeace ? const Color(0xFF4A132D) : const Color(0xFF0A2415),
          content: Text(
            message,
            style: TextStyle(
              color: isPeace ? const Color(0xFFFFB6DC) : const Color(0xFF00FF6A),
              fontSize: 12,
            ),
          ),
        ),
      );
  }

  void _activateStandardMode(bool enabled, void Function(bool) setter) {
    if (_instagramController.isPanelOpen) {
      _instagramController.setPanelOpen(false);
    }
    _vm.activateSearchMode(
      enabled: enabled,
      setter: setter,
      searchController: _searchController,
      focusNode: _searchFocusNode,
    );
  }

  Widget _buildInstagramToggleButton(bool isWar) {
    return AnimatedBuilder(
      animation: _instagramController,
      builder: (context, _) {
        final isActive = _instagramController.isPanelOpen;
        final accent =
        isWar ? const Color(0xFF00FF6A) : const Color(0xFFD81B60);

        return SizedBox(
          height: 38,
          child: OutlinedButton.icon(
            onPressed: _instagramController.togglePanel,
            style: OutlinedButton.styleFrom(
              backgroundColor:
              isActive ? accent.withOpacity(0.18) : Colors.transparent,
              foregroundColor: accent,
              side: BorderSide(
                color: isActive ? accent : accent.withOpacity(0.45),
                width: isActive ? 1.5 : 1.0,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            icon: const Icon(Icons.camera_alt_rounded, size: 16),
            label: const Text(
              'INSTAGRAM',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 11.5,
                letterSpacing: 0.5,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildIntelPanel() {
    return IntelPanelWidget(
      vm: _vm,
      exportCardKey: _exportCardKey,
      isExporting: _vm.isExporting,
      copiedTag: _vm.copiedTag,
      onCopy: (label, text) => _vm.copyText(label, text, onNotify: _showSnack),
      onCopyAll: (person) =>
          _vm.copyAllPersonDetails(person, onNotify: _showSnack),
      onDownloadImage: (person) => _vm.downloadPersonCardImage(
        person,
        exportCardKey: _exportCardKey,
        onNotify: _showSnack,
      ),
      onClose: () => setState(() => _drawerOpen = false),
    );
  }

  Widget _buildWorkspace() {
    return AnimatedBuilder(
      animation: _instagramController,
      builder: (context, _) {
        if (_instagramController.isPanelOpen) {
          return InstagramIntelPanelWidget(
            controller: _instagramController,
            isWar: _vm.warMode,
            onClose: () => _instagramController.setPanelOpen(false),
            onNotify: _showSnack,
          );
        }

        return LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 780;
            final panelWidth = isWide
                ? (constraints.maxWidth * 0.43).clamp(340.0, 480.0)
                : constraints.maxWidth;

            if (isWide) {
              return Row(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 240),
                    curve: Curves.easeOutCubic,
                    width: _drawerOpen ? panelWidth : 0,
                    child: ClipRect(
                      child: SizedBox(
                        width: panelWidth,
                        child: _buildIntelPanel(),
                      ),
                    ),
                  ),
                  if (_drawerOpen) const SizedBox(width: 10),
                  Expanded(
                    child: IntelMapWidget(
                      vm: _vm,
                      mapController: _mapController,
                    ),
                  ),
                ],
              );
            }

            return Column(
              children: [
                if (_drawerOpen) Flexible(flex: 5, child: _buildIntelPanel()),
                if (_drawerOpen) const SizedBox(height: 8),
                Expanded(
                  flex: 4,
                  child: IntelMapWidget(
                    vm: _vm,
                    mapController: _mapController,
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _vm,
      builder: (context, _) {
        final isWar = _vm.warMode;

        return Scaffold(
          backgroundColor:
          isWar ? const Color(0xFF030A06) : const Color(0xFFFFD6EB),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  HomeTopBar(
                    isWar: isWar,
                    drawerOpen: _drawerOpen,
                    statusText: _vm.statusText,
                    resultCount: _vm.results.length,
                    isSigningOut: _vm.isSigningOut,
                    onToggleDrawer: () =>
                        setState(() => _drawerOpen = !_drawerOpen),
                    onToggleWarMode: _vm.toggleWarMode,
                    onSignOut: () => _vm.signOut(ref, onNotify: _showSnack),
                  ),
                  const SizedBox(height: 8),
                  if (!isWar)
                    Expanded(
                      child: Center(
                        child: PeaceGlobeWidget(controller: _globeController),
                      ),
                    )
                  else ...[
                    Focus(
                      focusNode: _searchFocusNode,
                      child: GodsEyeSearchBar(
                        controller: _searchController,
                        isScanning: _vm.isScanning,
                        onChanged: _vm.updateQuery,
                        onSearch: () {
                          if (_instagramController.isPanelOpen) {
                            _instagramController.setPanelOpen(false);
                          }
                          _vm.submitSearch(
                            context: context,
                            searchController: _searchController,
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: SearchFilterBar(
                            vm: _vm,
                            ageController: _ageController,
                            cityController: _cityController,
                            districtController: _districtController,
                            motherController: _motherController,
                            fatherController: _fatherController,
                            onToggleAddress: (v) =>
                                _activateStandardMode(v, _vm.setIncludeAddress),
                            onToggleFamily: (v) =>
                                _activateStandardMode(v, _vm.setFamilySearch),
                            onAgeChanged: () =>
                                _vm.updateAgeFilterFromText(_ageController.text),
                            onSearchSubmit: () => _vm.submitSearch(
                              context: context,
                              searchController: _searchController,
                            ),
                            onClearFilters: () =>
                                _vm.clearAllFiltersWithControllers(
                                  ageController: _ageController,
                                  cityController: _cityController,
                                  districtController: _districtController,
                                  motherController: _motherController,
                                  fatherController: _fatherController,
                                ),
                            onToggleIpSearch: (v) =>
                                _activateStandardMode(v, _vm.setIpSearchMode),
                            onToggleWpSearch: (v) =>
                                _activateStandardMode(v, _vm.setWpSearchMode),
                          ),
                        ),
                        const SizedBox(width: 8),
                        _buildInstagramToggleButton(isWar),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Expanded(child: _buildWorkspace()),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}