import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'providers/support_provider.dart';
import 'widgets/support_tile.dart';
import 'widgets/faq_card.dart';
import 'support_chat_screen.dart';
import 'email_support_screen.dart';

class SupportScreen extends ConsumerWidget {
  const SupportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final faqs = ref.watch(faqProvider);

    return Scaffold(
      backgroundColor: const Color(0xffF7F7F7),

      appBar: AppBar(
        title: const Text("Support"),
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.black,
            size: 22,
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        centerTitle: true,

        backgroundColor: Colors.white,

        foregroundColor: Colors.black,

        elevation: 0,
      ),

      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 10),

            SupportTile(
              icon: Icons.email_outlined,
              title: "Email Support",
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const EmailSupportScreen()),
                );
              },
            ),

            SupportTile(
              icon: Icons.chat_outlined,

              title: "Chat Support",

              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SupportChatScreen()),
                );
              },
            ),

            const Padding(
              padding: EdgeInsets.all(16),

              child: Align(
                alignment: Alignment.centerLeft,

                child: Text(
                  "Frequently Asked Questions",

                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ),

            faqs.when(
              loading: () => const CircularProgressIndicator(),

              error: (e, s) => const Text("Unable to load FAQs"),

              data: (list) => list.isEmpty
                  ? const Text("No FAQs available")
                  : Column(children: list.map((e) => FaqCard(faq: e)).toList()),
            ),
          ],
        ),
      ),
    );
  }
}
