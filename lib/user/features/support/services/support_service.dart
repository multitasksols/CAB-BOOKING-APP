import 'package:dio/dio.dart';

import '../models/faq_model.dart';

class SupportService {
  final Dio dio;

  SupportService(this.dio);

  Future<List<FaqModel>> getFaqs() async {
    try {
      final response = await dio.get("/support/faqs");

      if (response.statusCode == 200) {
        final List data = response.data['data'] ?? [];

        return data.map((e) => FaqModel.fromJson(e)).toList();
      }

      throw Exception("Failed to load FAQs");
    } catch (e) {
      throw Exception(e.toString());
    }
  }
}
