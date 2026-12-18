import 'package:flutter_test/flutter_test.dart';
import 'package:cab_booking/user/features/booking_form/booking_payload.dart';

void main() {
  group('buildBookingPayload', () {
    test('adds delivery metadata and prepay payment for courier bookings', () {
      final payload = buildBookingPayload(
        serviceType: 'DELIVERY',
        pickupAddress: '123 Main St',
        dropoffAddress: '456 Collins St',
        pickupLat: -37.8136,
        pickupLng: 144.9631,
        dropoffLat: -37.8160,
        dropoffLng: 144.9640,
        fareEstimate: 28.5,
        paymentMethod: 'prepay',
        deliveryMetadata: {
          'delivery_type': 'Package',
          'instructions': 'Leave at the front desk',
          'sender_name': 'John Doe',
          'sender_phone': '+61400000000',
          'recipient_name': 'Jane Smith',
          'recipient_phone': '+61411111111',
        },
      );

      expect(payload['service_type'], 'DELIVERY');
      expect(payload['payment_method'], 'prepay');
      expect(payload['delivery_metadata']['delivery_type'], 'Package');
      expect(payload['delivery_metadata']['sender_name'], 'John Doe');
    });

    test('uses cab payment for standard rides', () {
      final payload = buildBookingPayload(
        serviceType: 'STANDARD',
        pickupAddress: 'Docklands',
        dropoffAddress: 'Southbank',
        pickupLat: -37.81,
        pickupLng: 144.95,
        dropoffLat: -37.82,
        dropoffLng: 144.96,
        fareEstimate: 24.0,
        paymentMethod: 'cab',
      );

      expect(payload['service_type'], 'STANDARD');
      expect(payload['payment_method'], 'cab');
      expect(payload['delivery_metadata'], isNull);
    });
  });
}
