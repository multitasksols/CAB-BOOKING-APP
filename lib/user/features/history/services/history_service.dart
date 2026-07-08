import 'package:dio/dio.dart';
import '../models/ride_model.dart';

class HistoryService {
  final Dio dio;

  HistoryService(this.dio);

  Future<List<RideModel>> getRideHistory() async {
    try {
      final response = await dio.get("/rides/history");

      if (response.statusCode == 200) {
        final List data = response.data['data'] ?? [];

        return data.map((ride) => RideModel.fromJson(ride)).toList();
      } else {
        throw Exception("Failed to load history");
      }
    } catch (e) {
      throw Exception(e.toString());
    }
  }
}
