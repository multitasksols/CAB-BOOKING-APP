import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:cab_booking/driver/features/home/driver_drawer.dart';
import 'package:cab_booking/driver/features/home/providers/driver_home_provider.dart';
import 'package:cab_booking/driver/features/history/trip_history_screen.dart';
import 'package:cab_booking/driver/features/earnings/driver_earnings_screen.dart';
import 'package:cab_booking/driver/features/profile/driver_profile_screen.dart';
import 'package:cab_booking/driver/features/wallet/driver_wallet_screen.dart';
import 'package:cab_booking/driver/features/support/driver_support_screen.dart';
import 'package:cab_booking/user/features/auth/auth_provider.dart';
import 'package:cab_booking/user/features/notifications/notification_screen.dart';
import 'package:cab_booking/user/features/notifications/providers/notification_provider.dart';
import 'package:cab_booking/core/constants/google_api.dart';
import 'package:cab_booking/user/features/auth/network/api_client.dart';

class DriverHomeScreen extends ConsumerStatefulWidget {
  const DriverHomeScreen({super.key});

  @override
  ConsumerState<DriverHomeScreen> createState() => _DriverHomeScreenState();
}

class _DriverHomeScreenState extends ConsumerState<DriverHomeScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _currentIndex = 0;
  GoogleMapController? _mapController;
  final Color _accentOrange = const Color(0xFFFD8A37);

  LatLng _driverLocation = const LatLng(31.5204, 74.3587);
  String _driverAddress = "Fetching location...";
  StreamSubscription<Position>? _positionStreamSub;

  @override
  void dispose() {
    _positionStreamSub?.cancel();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _fetchCurrentLocation();
  }

  Future<void> _fetchCurrentLocation() async {
    try {
      final bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return;

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) return;
      }
      if (permission == LocationPermission.deniedForever) return;

      // 1. FAST-PATH: Instant location fix from device cache (< 20ms)
      final Position? lastKnown = await Geolocator.getLastKnownPosition();
      if (lastKnown != null && mounted) {
        final fastLatLng = LatLng(lastKnown.latitude, lastKnown.longitude);
        setState(() {
          _driverLocation = fastLatLng;
        });
        _mapController?.moveCamera(
          CameraUpdate.newCameraPosition(
            CameraPosition(target: fastLatLng, zoom: 16.0),
          ),
        );
        _reverseGeocodeDriverLocation(fastLatLng);
      }

      // 2. High-accuracy real-time GPS stream listener
      _positionStreamSub = Geolocator.getPositionStream(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 10,
        ),
      ).listen((Position position) async {
        final newLocation = LatLng(position.latitude, position.longitude);

        if (mounted) {
          setState(() {
            _driverLocation = newLocation;
          });
          _mapController?.animateCamera(
            CameraUpdate.newCameraPosition(
              CameraPosition(target: newLocation, zoom: 16.0),
            ),
          );
        }

        _reverseGeocodeDriverLocation(newLocation);
      });
    } catch (e) {
      debugPrint("Error fetching driver location: $e");
    }
  }

  Future<void> _reverseGeocodeDriverLocation(LatLng location) async {
    try {
      // Primary: On-device Geocoding
      final placemarks = await placemarkFromCoordinates(
        location.latitude,
        location.longitude,
      );
      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        List<String> parts = [];
        if (place.subLocality != null && place.subLocality!.isNotEmpty) {
          parts.add(place.subLocality!);
        }
        if (place.locality != null && place.locality!.isNotEmpty) {
          parts.add(place.locality!);
        }
        if (parts.isEmpty && place.street != null && place.street!.isNotEmpty) {
          parts.add(place.street!);
        }
        final address = parts.join(", ").trim();
        if (address.isNotEmpty && mounted) {
          setState(() {
            _driverAddress = address;
          });
          _mapController?.showMarkerInfoWindow(const MarkerId('driver_location'));
          return;
        }
      }
    } catch (_) {
      // Fall through to Google API
    }

    // Secondary Fallback: Google Geocoding API via Dio
    try {
      final dio = ref.read(apiClientProvider).dio;
      final response = await dio.get(
        "https://maps.googleapis.com/maps/api/geocode/json",
        queryParameters: {
          "latlng": "${location.latitude},${location.longitude}",
          "key": GoogleApi.apiKey,
        },
      );
      if (response.statusCode == 200 &&
          response.data["status"] == "OK" &&
          response.data["results"] != null &&
          (response.data["results"] as List).isNotEmpty) {
        final formatted =
            response.data["results"][0]["formatted_address"]?.toString() ?? "";
        if (formatted.isNotEmpty && mounted) {
          setState(() {
            _driverAddress = formatted.split(',').take(2).join(',').trim();
          });
          _mapController?.showMarkerInfoWindow(const MarkerId('driver_location'));
        }
      }
    } catch (e) {
      debugPrint("Driver reverse geocoding API error: $e");
    }
  }



  Widget _buildNotificationBell(BuildContext context, WidgetRef ref) {
    final unreadCount = ref.watch(unreadNotificationCountProvider);

    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => const NotificationScreen(),
          ),
        );
      },
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 10),
              ],
            ),
            child: const Icon(Icons.notifications_none_rounded, color: Colors.black87, size: 22),
          ),
          if (unreadCount > 0)
            Positioned(
              right: -2,
              top: -2,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFFF3B30),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.white, width: 1.5),
                ),
                constraints: const BoxConstraints(
                  minWidth: 18,
                  minHeight: 18,
                ),
                child: Text(
                  unreadCount > 99 ? '99+' : '$unreadCount',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isOnline = ref.watch(driverOnlineProvider);

    // Dynamic views list for tabs
    final List<Widget> children = [
      _buildHomeTab(isOnline),
      const TripHistoryScreen(),
      const DriverEarningsScreen(),
      const DriverProfileScreen(showAppBar: false),
    ];

    return Scaffold(
      key: _scaffoldKey,
      extendBody: true,
      drawer: DriverDrawer(
        currentIndex: _currentIndex,
        onTabSelected: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: children,
      ),
      bottomNavigationBar: Container(
        margin: EdgeInsets.fromLTRB(16, 0, 16, MediaQuery.of(context).padding.bottom + 8),
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 20,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildNavItem(0, Icons.home_rounded, "Home"),
            _buildNavItem(1, Icons.directions_car_rounded, "Trips"),
            _buildNavItem(2, Icons.bar_chart_rounded, "Earnings"),
            _buildNavItem(3, Icons.person_rounded, "Profile"),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label) {
    final isSelected = _currentIndex == index;
    final activeColor = const Color(0xFFFD8A37);

    return InkWell(
      onTap: () {
        setState(() {
          _currentIndex = index;
        });
      },
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? activeColor.withOpacity(0.12) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected ? activeColor : Colors.grey.shade400,
              size: 24,
            ),
            if (isSelected) ...[
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  color: activeColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ]
          ],
        ),
      ),
    );
  }

  Widget _buildHomeTab(bool isOnline) {
    if (isOnline) {
      return _buildOnlineHome();
    }
    return _buildOfflineHome();
  }

  // 1. Offline Home UI Screen (Matches mock mockup screen)
  Widget _buildOfflineHome() {
    final auth = ref.watch(authProvider);
    final userName = auth.userName?.isNotEmpty == true ? auth.userName! : 'Adnan';

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      extendBody: true,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(left: 20.0, right: 20.0, top: 16.0, bottom: 100.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Top User Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.menu, color: Colors.black87),
                    onPressed: () => _scaffoldKey.currentState?.openDrawer(),
                  ),
                  Row(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const Text(
                            "Good Morning,",
                            style: TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.w500),
                          ),
                          Text(
                            "$userName 👋",
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
                          ),
                        ],
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            _currentIndex = 3; // Go to profile tab
                          });
                        },
                        child: const CircleAvatar(
                          radius: 18,
                          backgroundColor: Colors.white,
                          backgroundImage: AssetImage('assets/images/app_logo.jpeg'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      _buildNotificationBell(context, ref),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Go Online Switch Card
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.02),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Go Online",
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "Start accepting ride requests",
                          style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                        ),
                      ],
                    ),
                    Switch.adaptive(
                      value: ref.watch(driverOnlineProvider),
                      activeColor: _accentOrange,
                      onChanged: (val) async {
                        final msg = await ref.read(driverOnlineProvider.notifier).toggleStatus();
                        if (mounted) {
                          ScaffoldMessenger.of(context).hideCurrentSnackBar();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(msg),
                              backgroundColor: msg.startsWith("❌") ? Colors.red.shade700 : Colors.green.shade700,
                              behavior: SnackBarBehavior.floating,
                              duration: const Duration(seconds: 3),
                            ),
                          );
                        }
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Wallet Balance Card
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const DriverWalletScreen()),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: _accentOrange,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: _accentOrange.withOpacity(0.3),
                        blurRadius: 14,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text(
                            "Wallet Balance",
                            style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w600),
                          ),
                          SizedBox(height: 6),
                          Text(
                            "AUD 12,450",
                            style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.18),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.account_balance_wallet_rounded, color: Colors.white, size: 28),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 28),

              // Today's Summary Row
              const Text(
                "Today's Summary",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(vertical: 20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.015),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildSummaryItem("12", "Trips"),
                    _buildSummaryDivider(),
                    _buildSummaryItem("8.4", "Hours"),
                    _buildSummaryDivider(),
                    _buildSummaryItem("AUD 5,320", "Earnings"),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              // Quick Actions Grid Row
              const Text(
                "Quick Actions",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  _buildQuickActionTile("My Trips", Icons.directions_car_filled_rounded, () {
                    setState(() {
                      _currentIndex = 1;
                    });
                  }),
                  const SizedBox(width: 14),
                  _buildQuickActionTile("Earnings", Icons.bar_chart_rounded, () {
                    setState(() {
                      _currentIndex = 2;
                    });
                  }),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  _buildQuickActionTile("Profile", Icons.person_rounded, () {
                    setState(() {
                      _currentIndex = 3;
                    });
                  }),
                  const SizedBox(width: 14),
                  _buildQuickActionTile("Support", Icons.support_agent_rounded, () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const DriverSupportScreen(),
                      ),
                    );
                  }),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryItem(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(fontSize: 12, color: Colors.grey.shade500, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }

  Widget _buildSummaryDivider() {
    return Container(
      width: 1.5,
      height: 28,
      color: Colors.grey.shade200,
    );
  }

  Widget _buildQuickActionTile(String title, IconData icon, VoidCallback onTap) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.015),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: _accentOrange.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: _accentOrange, size: 22),
              ),
              const SizedBox(height: 10),
              Text(
                title,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black87),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 2. Online Home UI Screen (Matches mock mockup screen)
  Widget _buildOnlineHome() {
    return Scaffold(
      extendBody: true,
      body: Stack(
        children: [
          // Full-screen Map Background
          Positioned.fill(
            child: GoogleMap(
              initialCameraPosition: CameraPosition(
                target: _driverLocation,
                zoom: 16.0,
              ),
              zoomControlsEnabled: false,
              myLocationButtonEnabled: false,
              compassEnabled: false,
              markers: const {},
              onMapCreated: (controller) {
                _mapController = controller;
                _mapController?.moveCamera(CameraUpdate.newCameraPosition(
                  CameraPosition(target: _driverLocation, zoom: 16.0),
                ));
              },
            ),
          ),

          // Center Pointer Pin + Floating Address Card Bubble
          Align(
            alignment: Alignment.center,
            child: Container(
              transform: Matrix4.translationValues(0.0, -26.0, 0.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Floating Address Bubble
                  Container(
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.78,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.90),
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.25),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.my_location_rounded,
                          color: Color(0xFFFD8A37),
                          size: 15,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            _driverAddress,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Pin Triangle Pointer
                  const Icon(Icons.arrow_drop_down, color: Colors.black, size: 16),
                  Container(
                    width: 2.5,
                    height: 12,
                    color: const Color(0xFFFD8A37),
                  ),
                  Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFD8A37),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3.5),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFFD8A37).withValues(alpha: 0.4),
                          blurRadius: 6,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // GPS Recenter Button
          Positioned(
            right: 16,
            bottom: 240,
            child: FloatingActionButton.small(
              heroTag: 'driver_recenter_btn',
              backgroundColor: Colors.white,
              foregroundColor: const Color(0xFFFD8A37),
              onPressed: () async {
                try {
                  final pos = await Geolocator.getCurrentPosition(
                    desiredAccuracy: LocationAccuracy.high,
                  );
                  final latLng = LatLng(pos.latitude, pos.longitude);
                  setState(() {
                    _driverLocation = latLng;
                  });
                  _mapController?.animateCamera(
                    CameraUpdate.newCameraPosition(
                      CameraPosition(target: latLng, zoom: 16.5),
                    ),
                  );
                  _reverseGeocodeDriverLocation(latLng);
                } catch (e) {
                  debugPrint("Driver recenter error: $e");
                }
              },
              child: const Icon(Icons.my_location),
            ),
          ),

          // Custom Online Header
          Positioned(
            top: MediaQuery.of(context).padding.top + 12,
            left: 16,
            right: 16,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Hamburger Menu
                GestureDetector(
                  onTap: () => _scaffoldKey.currentState?.openDrawer(),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 10),
                      ],
                    ),
                    child: const Icon(Icons.menu, color: Colors.black87, size: 22),
                  ),
                ),

                // You are Online pill
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.85),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(color: Colors.green, shape: BoxShape.circle),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        "You are Online",
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                    ],
                  ),
                ),

                // Notification Bell
                _buildNotificationBell(context, ref),
              ],
            ),
          ),

          // Bottom floating Sheet (Matches design)
          Positioned(
            bottom: 94,
            left: 16,
            right: 16,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 20,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    "You're online",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    "You will receive ride requests",
                    style: TextStyle(fontSize: 13, color: Colors.grey, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 20),
                  // Go Offline Button
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: OutlinedButton(
                      onPressed: () {
                        ref.read(driverOnlineProvider.notifier).toggleStatus();
                      },
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.redAccent, width: 1.5),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      child: const Text(
                        "Go Offline",
                        style: TextStyle(color: Colors.redAccent, fontSize: 15, fontWeight: FontWeight.bold),
                      ),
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
