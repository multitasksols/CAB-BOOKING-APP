import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class VehicleOption {
  final String title;
  final String subtitle;
  final String price;
  final String eta;
  final IconData icon;

  const VehicleOption({
    required this.title,
    required this.subtitle,
    required this.price,
    required this.eta,
    required this.icon,
  });
}

class ServiceState {
  final String serviceName;
  final String pickup;
  final String destination;
  final int selectedVehicle;
  final List<VehicleOption> vehicles;

  const ServiceState({
    required this.serviceName,
    required this.pickup,
    required this.destination,
    required this.selectedVehicle,
    required this.vehicles,
  });

  ServiceState copyWith({
    String? serviceName,
    String? pickup,
    String? destination,
    int? selectedVehicle,
    List<VehicleOption>? vehicles,
  }) {
    return ServiceState(
      serviceName: serviceName ?? this.serviceName,
      pickup: pickup ?? this.pickup,
      destination: destination ?? this.destination,
      selectedVehicle: selectedVehicle ?? this.selectedVehicle,
      vehicles: vehicles ?? this.vehicles,
    );
  }
}

class ServiceNotifier extends Notifier<ServiceState> {
  @override
  ServiceState build() {
    return const ServiceState(
      serviceName: '',
      pickup: '',
      destination: '',
      selectedVehicle: 0,
      vehicles: [],
    );
  }

  void initialize({
    required String serviceName,
    required String pickup,
    required String destination,
    required List<VehicleOption> vehicles,
  }) {
    state = state.copyWith(
      serviceName: serviceName,
      pickup: pickup,
      destination: destination,
      vehicles: vehicles,
      selectedVehicle: 0,
    );
  }

  void selectVehicle(int index) {
    state = state.copyWith(selectedVehicle: index);
  }

  /// Utility mock data retrieval method mapped to service names
  static List<VehicleOption> getVehicles(String serviceName) {
    switch (serviceName) {
      case 'Freight':
        return const [
          VehicleOption(
            title: 'Mini Truck',
            subtitle: 'Eco Carrier',
            price: '35.00',
            eta: '5 min',
            icon: Icons.local_shipping,
          ),
          VehicleOption(
            title: 'Large Box Truck',
            subtitle: 'Heavy Carrier',
            price: '65.00',
            eta: '10 min',
            icon: Icons.rv_hookup,
          ),
        ];
      case 'Couriers':
        return const [
          VehicleOption(
            title: 'Motorbike',
            subtitle: 'Fast Document Delivery',
            price: '10.00',
            eta: '3 min',
            icon: Icons.two_wheeler,
          ),
          VehicleOption(
            title: 'Courier Van',
            subtitle: 'Parcel Box Shipping',
            price: '18.00',
            eta: '7 min',
            icon: Icons.bakery_dining,
          ),
        ];
      default:
        return const [
          VehicleOption(
            title: 'Economy Sedan',
            subtitle: 'Affordable everyday rides',
            price: '4.50',
            eta: '4 min',
            icon: Icons.directions_car,
          ),
          VehicleOption(
            title: 'Comfort SUV',
            subtitle: 'Spacious premium rides',
            price: '9.00',
            eta: '6 min',
            icon: Icons.airport_shuttle,
          ),
        ];
    }
  }
}

final serviceProvider = NotifierProvider<ServiceNotifier, ServiceState>(
  ServiceNotifier.new,
);
