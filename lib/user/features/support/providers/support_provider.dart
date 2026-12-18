import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/dio_client.dart';
import '../models/faq_model.dart';
import '../services/support_service.dart';

final supportServiceProvider = Provider<SupportService>((ref) {
  return SupportService(ref.read(dioProvider));
});

final faqProvider = FutureProvider<List<FaqModel>>((ref) async {
  return ref.read(supportServiceProvider).getFaqs();
});
