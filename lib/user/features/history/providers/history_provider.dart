import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/ride_model.dart';
import '../services/history_service.dart';
import 'package:dio/dio.dart';

final dioProvider = Provider<Dio>((ref) {
  return Dio(
    BaseOptions(
      baseUrl: "https://your-api.com/api",
      connectTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(seconds: 20),
    ),
  );
});

final historyServiceProvider = Provider<HistoryService>((ref) {
  return HistoryService(ref.read(dioProvider));
});

final historyProvider = FutureProvider<List<RideModel>>((ref) async {
  final service = ref.read(historyServiceProvider);

  return service.getRideHistory();
});
