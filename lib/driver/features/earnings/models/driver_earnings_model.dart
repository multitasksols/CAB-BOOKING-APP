class EarningTransaction {
  final String id;
  final String title;
  final String time;
  final double amount;
  final bool isRide;

  const EarningTransaction({
    required this.id,
    required this.title,
    required this.time,
    required this.amount,
    required this.isRide,
  });

  factory EarningTransaction.fromJson(Map<String, dynamic> json) {
    return EarningTransaction(
      id: json['id']?.toString() ?? '',
      title: json['title'] ?? 'Transaction',
      time: json['time'] ?? json['created_at'] ?? '',
      amount: double.tryParse(json['amount']?.toString() ?? '0') ?? 0.0,
      isRide: json['is_ride'] ?? json['type'] == 'ride' ?? true,
    );
  }
}

class DriverEarningsModel {
  final double totalEarnings;
  final double fareEarnings;
  final double incentiveEarnings;
  final double otherEarnings;
  final int totalTrips;
  final double totalHours;
  final List<EarningTransaction> transactions;

  const DriverEarningsModel({
    required this.totalEarnings,
    required this.fareEarnings,
    required this.incentiveEarnings,
    required this.otherEarnings,
    required this.totalTrips,
    required this.totalHours,
    required this.transactions,
  });

  factory DriverEarningsModel.fromJson(Map<String, dynamic> json) {
    var rawTx = json['transactions'] as List?;
    List<EarningTransaction> txList = rawTx != null
        ? rawTx.map((e) => EarningTransaction.fromJson(e)).toList()
        : [];

    return DriverEarningsModel(
      totalEarnings: double.tryParse(json['total_earnings']?.toString() ?? '0') ?? 0.0,
      fareEarnings: double.tryParse(json['fare_earnings']?.toString() ?? '0') ?? 0.0,
      incentiveEarnings: double.tryParse(json['incentive_earnings']?.toString() ?? '0') ?? 0.0,
      otherEarnings: double.tryParse(json['other_earnings']?.toString() ?? '0') ?? 0.0,
      totalTrips: json['total_trips'] ?? 0,
      totalHours: double.tryParse(json['total_hours']?.toString() ?? '0') ?? 0.0,
      transactions: txList,
    );
  }
}
