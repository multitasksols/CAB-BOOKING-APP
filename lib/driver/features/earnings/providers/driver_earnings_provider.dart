import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/driver_earnings_model.dart';
import '../services/driver_earnings_service.dart';

final driverEarningsProvider = FutureProvider.family<DriverEarningsModel, String>((ref, period) async {
  final service = ref.watch(driverEarningsServiceProvider);
  try {
    return await service.getEarnings(period);
  } catch (e) {
    // Provide fallback mock data if backend endpoint is unavailable
    return _getFallbackData(period);
  }
});

DriverEarningsModel _getFallbackData(String period) {
  if (period == 'weekly') {
    return const DriverEarningsModel(
      totalEarnings: 32450.0,
      fareEarnings: 28500.0,
      incentiveEarnings: 3000.0,
      otherEarnings: 950.0,
      totalTrips: 68,
      totalHours: 42.5,
      transactions: [
        EarningTransaction(id: "1", title: "Weekly Bonus", time: "Mon - Sun", amount: 3000.0, isRide: false),
        EarningTransaction(id: "2", title: "Completed Rides (68)", time: "This Week", amount: 28500.0, isRide: true),
      ],
    );
  } else if (period == 'monthly') {
    return const DriverEarningsModel(
      totalEarnings: 128500.0,
      fareEarnings: 114000.0,
      incentiveEarnings: 11000.0,
      otherEarnings: 3500.0,
      totalTrips: 265,
      totalHours: 165.0,
      transactions: [
        EarningTransaction(id: "1", title: "Monthly Performance Bonus", time: "July 2026", amount: 11000.0, isRide: false),
        EarningTransaction(id: "2", title: "Completed Rides (265)", time: "July 2026", amount: 114000.0, isRide: true),
      ],
    );
  }

  return const DriverEarningsModel(
    totalEarnings: 5320.0,
    fareEarnings: 4800.0,
    incentiveEarnings: 400.0,
    otherEarnings: 120.0,
    totalTrips: 12,
    totalHours: 8.4,
    transactions: [
      EarningTransaction(id: "1", title: "Ride #TRP12344", time: "10:30 AM", amount: 450.0, isRide: true),
      EarningTransaction(id: "2", title: "Ride #TRP12343", time: "09:15 AM", amount: 320.0, isRide: true),
      EarningTransaction(id: "3", title: "Peak Hour Incentive", time: "08:00 AM", amount: 150.0, isRide: false),
    ],
  );
}
