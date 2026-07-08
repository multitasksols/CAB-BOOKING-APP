import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';

import '../models/faq_model.dart';
import '../services/support_service.dart';

final supportDioProvider = Provider<Dio>((ref) {
  return Dio(BaseOptions(baseUrl: "https://your-api.com/api"));
});

final supportServiceProvider = Provider<SupportService>((ref) {
  return SupportService(ref.read(supportDioProvider));
});

final faqProvider = FutureProvider<List<FaqModel>>((ref) async {
  return ref.read(supportServiceProvider).getFaqs();
});
