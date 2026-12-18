import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import 'saved_places_provider.dart';
import 'saved_place_map_picker_screen.dart';
import '../home/home_provider.dart';
import '../services/service_screen.dart';
import '../services/service_provider.dart';
import '../auth/network/api_client.dart';
import '../../../core/constants/google_api.dart';

const Color kAccentOrange = Color(0xFFFD8A37);

class SavedPlacesScreen extends ConsumerWidget {
  const SavedPlacesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final places = ref.watch(savedPlacesProvider);

    return Scaffold(
      backgroundColor: const Color(0xffF7F7F7),
      appBar: AppBar(
        title: const Text("Saved Places"),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 22),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: places.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Text(
                  "No saved places yet.\nAdd Home, Work, or any favorite address for faster booking.",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey.shade600),
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: places.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final place = places[index];
                final icon = place.label.toLowerCase() == 'home'
                    ? Icons.home_outlined
                    : place.label.toLowerCase() == 'work'
                    ? Icons.work_outline
                    : Icons.place_outlined;

                return GestureDetector(
                  onTap: () => _useAsDestination(context, ref, place),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: kAccentOrange.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(icon, color: kAccentOrange),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                place.label,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                place.address,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Colors.grey.shade600,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.delete_outline,
                            color: Colors.redAccent,
                          ),
                          onPressed: () {
                            ref
                                .read(savedPlacesProvider.notifier)
                                .removePlace(place.id);
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: kAccentOrange,
        icon: const Icon(Icons.add),
        label: const Text("Add Place"),
        onPressed: () => _showAddPlaceSheet(context, ref),
      ),
    );
  }

  Future<void> _useAsDestination(
    BuildContext context,
    WidgetRef ref,
    SavedPlace place,
  ) async {
    final homeState = ref.read(homeProvider);
    if (homeState.pickupLocation == null) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Still getting your current location — try again in a moment.",
          ),
        ),
      );
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final destinationLatLng = (place.latitude != null && place.longitude != null)
          ? LatLng(place.latitude!, place.longitude!)
          : await _geocodeAddress(ref, place.address);
      if (destinationLatLng == null) {
        throw Exception("No coordinates found for this address");
      }

      final homeNotifier = ref.read(homeProvider.notifier);
      await homeNotifier.updateDestination(
        address: place.address,
        location: destinationLatLng,
      );

      final updatedHomeState = ref.read(homeProvider);

      if (!context.mounted) return;
      Navigator.pop(context); // close loading dialog

      // The destination is set, so jump straight to the city ride
      // service screen to pick a vehicle.
      ref
          .read(serviceProvider.notifier)
          .initialize(
            serviceName: "Ride",
            pickup: updatedHomeState.pickup,
            destination: updatedHomeState.destination,
            pickupLatLng: updatedHomeState.pickupLocation,
            destinationLatLng:
                updatedHomeState.destinationLocation ?? destinationLatLng,
          );

      if (!context.mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ServiceScreen(
            serviceIndex: 0,
            serviceName: "Ride",
            serviceSubtitle: "Book a ride",
            pickupAddress: updatedHomeState.pickup,
            destinationAddress: updatedHomeState.destination,
            serviceColor: const Color.fromARGB(255, 235, 152, 64),
            serviceIcon: Icons.directions_car,
          ),
        ),
      );
    } catch (e) {
      debugPrint("❌ Failed to use saved place as destination: $e");
      if (context.mounted) {
        Navigator.pop(context); // close loading dialog
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Couldn't locate that address. Please try again."),
          ),
        );
      }
    }
  }

  /// Geocodes an address to coordinates using the same Google Geocoding
  /// API + Dio client as home_screen.dart.
  Future<LatLng?> _geocodeAddress(WidgetRef ref, String address) async {
    final dio = ref.read(apiClientProvider).dio;

    for (int attempt = 1; attempt <= 2; attempt++) {
      try {
        final response = await dio.get(
          "https://maps.googleapis.com/maps/api/geocode/json",
          queryParameters: {"address": address, "key": GoogleApi.apiKey},
        );

        final status = response.data["status"];
        final results = response.data["results"] as List?;

        if (response.statusCode == 200 &&
            status == "OK" &&
            results != null &&
            results.isNotEmpty) {
          final location = results[0]["geometry"]["location"];
          return LatLng(
            double.tryParse(location["lat"]?.toString() ?? "0") ?? 0.0,
            double.tryParse(location["lng"]?.toString() ?? "0") ?? 0.0,
          );
        }

        debugPrint("⚠️ Geocoding API status for '$address': $status");
        return null;
      } catch (e) {
        debugPrint(
          "❌ Geocoding API error (attempt $attempt) for '$address': $e",
        );
        if (attempt < 2) {
          await Future.delayed(const Duration(seconds: 1));
          continue;
        }
        return null;
      }
    }
    return null;
  }

  void _showAddPlaceSheet(BuildContext context, WidgetRef ref) {
    final addressController = TextEditingController();
    final customLabelController = TextEditingController();
    String selectedLabel = "Home";
    double? selectedLat;
    double? selectedLng;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: StatefulBuilder(
            builder: (context, setModalState) {
              Future<void> pickFromMap() async {
                final result = await Navigator.push<Map<String, dynamic>>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const SavedPlaceMapPickerScreen(),
                  ),
                );

                if (result != null) {
                  setModalState(() {
                    addressController.text = result['address'] ?? '';
                    selectedLat = result['latitude'] as double?;
                    selectedLng = result['longitude'] as double?;
                  });
                }
              }

              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    "Add Place",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    initialValue: selectedLabel,
                    decoration: const InputDecoration(labelText: "Label"),
                    items: ["Home", "Work", "Other"]
                        .map((b) => DropdownMenuItem(value: b, child: Text(b)))
                        .toList(),
                    onChanged: (value) =>
                        setModalState(() => selectedLabel = value!),
                  ),
                  if (selectedLabel == "Other") ...[
                    const SizedBox(height: 12),
                    TextField(
                      controller: customLabelController,
                      decoration: const InputDecoration(
                        labelText: "Custom Name",
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  TextField(
                    controller: addressController,
                    decoration: InputDecoration(
                      labelText: "Address",
                      hintText: "Type address or pick from map",
                      suffixIcon: IconButton(
                        icon: const Icon(
                          Icons.map_outlined,
                          color: kAccentOrange,
                        ),
                        tooltip: "Pick from Map",
                        onPressed: pickFromMap,
                      ),
                    ),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: kAccentOrange,
                        side: const BorderSide(color: kAccentOrange),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      icon: const Icon(Icons.map_outlined, size: 18),
                      label: const Text("Select location on Map"),
                      onPressed: pickFromMap,
                    ),
                  ),
                  if (selectedLat != null && selectedLng != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      "📍 Exact coordinates set: (${selectedLat!.toStringAsFixed(5)}, ${selectedLng!.toStringAsFixed(5)})",
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.green.shade700,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 50,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: kAccentOrange,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () {
                        final address = addressController.text.trim();
                        if (address.isEmpty) return;

                        final label = selectedLabel == "Other"
                            ? (customLabelController.text.trim().isEmpty
                                  ? "Other"
                                  : customLabelController.text.trim())
                            : selectedLabel;

                        ref
                            .read(savedPlacesProvider.notifier)
                            .addPlace(
                              label: label,
                              address: address,
                              latitude: selectedLat,
                              longitude: selectedLng,
                            );
                        Navigator.pop(context);
                      },
                      child: const Text("Save Place"),
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}
