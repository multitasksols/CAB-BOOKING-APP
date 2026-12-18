import 'package:cab_booking/user/features/services/service_provider.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('resolveDisplayFare', () {
    test('prefers the explicit fare passed from the previous screen', () {
      final state = const ServiceState(
        serviceName: 'Courier',
        pickup: 'A',
        destination: 'B',
        selectedVehicle: 0,
        backendVehicles: [],
        isLoadingVehicles: false,
        fareEstimates: {},
        isLoadingFares: false,
      );

      final fare = resolveDisplayFare(
        incomingFare: 245,
        serviceState: state,
        vehicle: null,
      );

      expect(fare, 245);
    });

    test('uses the backend fare estimate when available', () {
      final vehicle = BackendVehicle(
        id: 'v1',
        serviceType: 'DELIVERY',
        make: 'Tesla',
        model: 'Model 3',
        plateNumber: 'ABC-123',
        capacity: 4,
        status: 'active',
        childRestraints: const [],
        baseFare: 100,
        perKmRate: 5,
      );

      final state = ServiceState(
        serviceName: 'Courier',
        pickup: 'A',
        destination: 'B',
        selectedVehicle: 0,
        backendVehicles: [vehicle],
        isLoadingVehicles: false,
        fareEstimates: {'v1': 183.6},
        isLoadingFares: false,
      );

      final fare = resolveDisplayFare(
        incomingFare: 0,
        serviceState: state,
        vehicle: vehicle,
      );

      expect(fare, 184);
    });
  });
}
