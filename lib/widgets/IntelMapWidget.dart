import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../viewModel/home/HomePageViewModel.dart';

class IntelMapWidget extends StatelessWidget {
  final HomePageViewModel vm;
  final MapController mapController;

  const IntelMapWidget({
    super.key,
    required this.vm,
    required this.mapController,
  });

  @override
  Widget build(BuildContext context) {
    const neon = Color(0xFF00FF6A);
    const panelBg = Color(0xFF07140D);
    const muted = Color(0xFF7BB891);

    final center = LatLng(vm.mapLat, vm.mapLng);

    return Container(
      decoration: BoxDecoration(
        color: panelBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: neon.withValues(alpha: 0.45)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          FlutterMap(
            mapController: mapController,
            options: MapOptions(
              initialCenter: center,
              initialZoom: vm.mapZoom,
              minZoom: 3,
              maxZoom: 18,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.godseye.app',
              ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: center,
                    width: 44,
                    height: 44,
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF031108).withValues(alpha: 0.9),
                        shape: BoxShape.circle,
                        border: Border.all(color: neon, width: 2.5),
                        boxShadow: [
                          BoxShadow(
                            color: neon.withValues(alpha: 0.55),
                            blurRadius: 12,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.location_on,
                        color: neon,
                        size: 24,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          Positioned(
            top: 10,
            left: 10,
            right: 10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: const Color(0xFF040E08).withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: neon.withValues(alpha: 0.4)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.my_location, color: neon, size: 15),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      vm.selectedPin?.locationLabel ??
                          '${vm.mapLat.toStringAsFixed(4)}, ${vm.mapLng.toStringAsFixed(4)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFFE9FFF2),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Z${vm.mapZoom.toStringAsFixed(1)}',
                    style: const TextStyle(
                      color: muted,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}