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

  Future<bool> submitTicket({
    required String name,
    required String email,
    required String subject,
    required String message,
    String? category,
    String? priority,
  }) async {
    try {
      final data = {
        'name': name,
        'email': email,
        'subject': subject,
        'message': message,
      };
      if (category != null) data['category'] = category;
      if (priority != null) data['priority'] = priority;

      final response = await dio.post(
        '/support/ticket',
        data: data,
      );

      if (response.statusCode == 201) {
        return true;
      }
      return false;
    } catch (e) {
      print('Failed to submit ticket: $e');
      return false;
    }
  }
}
