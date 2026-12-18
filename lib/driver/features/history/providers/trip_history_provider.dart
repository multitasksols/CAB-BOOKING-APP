import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/trip_history_model.dart';
import '../services/trip_history_service.dart';

final tripHistoryProvider = FutureProvider<List<TripHistoryModel>>((ref) async {
  final service = ref.watch(tripHistoryServiceProvider);
  return service.getTripHistory();
});
