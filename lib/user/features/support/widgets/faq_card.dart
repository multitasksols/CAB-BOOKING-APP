import 'package:flutter/material.dart';

import '../models/faq_model.dart';

class FaqCard extends StatelessWidget {
  final FaqModel faq;

  const FaqCard({super.key, required this.faq});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius: BorderRadius.circular(18),
      ),

      child: ExpansionTile(
        title: Text(
          faq.question,

          style: const TextStyle(fontWeight: FontWeight.w600),
        ),

        children: [
          Padding(
            padding: const EdgeInsets.all(16),

            child: Text(faq.answer, style: const TextStyle(color: Colors.grey)),
          ),
        ],
      ),
    );
  }
}
