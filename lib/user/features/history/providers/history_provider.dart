import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cab_booking/core/constants/dio_client.dart';
import '../models/ride_model.dart';
import '../services/history_service.dart';

final historyServiceProvider = Provider<HistoryService>((ref) {
  return HistoryService(ref.read(dioProvider));
});

final historyProvider = FutureProvider<List<RideModel>>((ref) async {
  final service = ref.read(historyServiceProvider);

  return service.getRideHistory();
});
