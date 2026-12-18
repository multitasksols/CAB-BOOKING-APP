class PlaceModel {
  final String name;
  final String placeId;
  final double latitude;
  final double longitude;

  const PlaceModel({
    required this.name,
    required this.placeId,
    required this.latitude,
    required this.longitude,
  });

  PlaceModel copyWith({
    String? name,
    String? placeId,
    double? latitude,
    double? longitude,
  }) {
    return PlaceModel(
      name: name ?? this.name,
      placeId: placeId ?? this.placeId,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }
}
