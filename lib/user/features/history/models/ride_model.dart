class RideModel {
  final int id;
  final String status;
  final String pickup;
  final String destination;
  final double fare;
  final String distance;
  final String date;

  RideModel({
    required this.id,
    required this.status,
    required this.pickup,
    required this.destination,
    required this.fare,
    required this.distance,
    required this.date,
  });

  factory RideModel.fromJson(Map<String, dynamic> json) {
    return RideModel(
      id: json['id'] ?? 0,
      status: json['status'] ?? '',
      pickup: json['pickup'] ?? '',
      destination: json['destination'] ?? '',
      fare: double.tryParse(json['fare'].toString()) ?? 0,
      distance: json['distance'] ?? '',
      date: json['date'] ?? '',
    );
  }
}
