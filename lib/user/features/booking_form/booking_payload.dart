Map<String, dynamic> buildBookingPayload({
  required String serviceType,
  required String pickupAddress,
  required String dropoffAddress,
  required double pickupLat,
  required double pickupLng,
  required double dropoffLat,
  required double dropoffLng,
  required double fareEstimate,
  required String paymentMethod,
  String? scheduledTime,
  Map<String, dynamic>? deliveryMetadata,
  Map<String, dynamic>? ndisMetadata,
  Map<String, dynamic>? schoolMetadata,
}) {
  final payload = <String, dynamic>{
    'service_type': serviceType.trim().toUpperCase(),
    'pickup_address': pickupAddress.trim(),
    'dropoff_address': dropoffAddress.trim(),
    'pickup_lat': pickupLat,
    'pickup_lng': pickupLng,
    'dropoff_lat': dropoffLat,
    'dropoff_lng': dropoffLng,
    'fare_estimate': fareEstimate,
    'payment_method': paymentMethod.trim().toLowerCase(),
  };

  if (scheduledTime != null && scheduledTime.isNotEmpty) {
    payload['scheduled_time'] = scheduledTime;
  }

  if (deliveryMetadata != null && deliveryMetadata.isNotEmpty) {
    payload['delivery_metadata'] = deliveryMetadata;
  }

  if (ndisMetadata != null && ndisMetadata.isNotEmpty) {
    payload['ndis_metadata'] = ndisMetadata;
  }

  if (schoolMetadata != null && schoolMetadata.isNotEmpty) {
    payload['school_metadata'] = schoolMetadata;
  }

  return payload;
}
