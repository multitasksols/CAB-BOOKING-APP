import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../home_provider.dart';

enum MapMode { home, service }

class MapView extends ConsumerStatefulWidget {
  final MapMode mode;

  const MapView({super.key, required this.mode});

  @override
  ConsumerState<MapView> createState() => _MapViewState();
}

class _MapViewState extends ConsumerState<MapView> {
  final MapController _mapController = MapController();

  @override
  void initState() {
    super.initState();

    ref.listenManual(homeProvider, (previous, next) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;

        /// 🚗 SERVICE MODE → FIT ROUTE
        if (widget.mode == MapMode.service && next.routePoints.isNotEmpty) {
          final bounds = LatLngBounds.fromPoints(next.routePoints);

          _mapController.fitCamera(
            CameraFit.bounds(
              bounds: bounds,
              padding: const EdgeInsets.only(
                left: 70,
                right: 70,
                top: 120,
                bottom: 360,
              ),
            ),
          );
        }
        /// 🏠 HOME MODE → CENTER PICKUP ONLY
        else if (widget.mode == MapMode.home && next.pickupLocation != null) {
          _mapController.move(next.pickupLocation!, 16.5);
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final home = ref.watch(homeProvider);

    final center = home.pickupLocation ?? const LatLng(31.5204, 74.3587);

    return Stack(
      children: [
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: center,
            initialZoom: 16,
            minZoom: 3,
            maxZoom: 19,
          ),
          children: [
            TileLayer(
              urlTemplate: "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
              userAgentPackageName: "com.example.cab_booking",
            ),

            /// 🚗 ROUTE ONLY IN SERVICE MODE
            if (widget.mode == MapMode.service && home.routePoints.isNotEmpty)
              PolylineLayer(
                polylines: [
                  Polyline(
                    points: home.routePoints,
                    strokeWidth: 5,
                    color: const Color(0xFFFD8A37),
                  ),
                ],
              ),

            /// PICKUP MARKER (always visible)
            if (home.pickupLocation != null)
              MarkerLayer(
                markers: [
                  Marker(
                    point: home.pickupLocation!,
                    width: 180,
                    height: 70,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          constraints: const BoxConstraints(maxWidth: 150),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(.15),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Text(
                            home.pickup,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          width: 18,
                          height: 18,
                          decoration: BoxDecoration(
                            color: const Color(0xFFFD8A37),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 3),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

            /// DESTINATION MARKER ONLY IN SERVICE MODE
            if (widget.mode == MapMode.service &&
                home.destinationLocation != null)
              MarkerLayer(
                markers: [
                  Marker(
                    point: home.destinationLocation!,
                    width: 48,
                    height: 48,
                    child: const Icon(
                      Icons.location_on_rounded,
                      color: Colors.red,
                      size: 42,
                    ),
                  ),
                ],
              ),
          ],
        ),

        /// MENU BUTTON (HOME ONLY)
        if (widget.mode == MapMode.home)
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.only(left: 16, top: 12),
              child: Align(
                alignment: Alignment.topLeft,
                child: Material(
                  elevation: 6,
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  child: InkWell(
                    onTap: () {},
                    child: const SizedBox(
                      width: 52,
                      height: 52,
                      child: Icon(Icons.menu),
                    ),
                  ),
                ),
              ),
            ),
          ),

        /// CURRENT LOCATION BUTTON
        Positioned(
          right: 16,
          top: 300,
          child: Material(
            elevation: 6,
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () {
                if (home.pickupLocation != null) {
                  _mapController.move(home.pickupLocation!, 16.5);
                }
              },
              child: const SizedBox(
                width: 54,
                height: 54,
                child: Icon(Icons.my_location, color: Color(0xFFFD8A37)),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
