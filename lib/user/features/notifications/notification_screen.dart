import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'providers/notification_provider.dart';
import 'widgets/notification_card.dart';

class NotificationScreen extends ConsumerWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifications = ref.watch(notificationProvider);

    return Scaffold(
      backgroundColor: const Color(0xffF7F7F7),

      appBar: AppBar(
        title: const Text("Notifications"),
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

        elevation: 0,

        backgroundColor: Colors.white,

        foregroundColor: Colors.black,
      ),

      body: notifications.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: Color(0xFFFD8A37)),
        ),

        error: (e, s) => Center(
          child: ElevatedButton(
            onPressed: () {
              ref.refresh(notificationProvider);
            },

            child: const Text("Retry"),
          ),
        ),

        data: (list) => list.isEmpty
            ? const Center(child: Text("No notifications"))
            : RefreshIndicator(
                color: const Color(0xFFFD8A37),

                onRefresh: () async {
                  ref.refresh(notificationProvider);
                },

                child: ListView.builder(
                  itemCount: list.length,

                  itemBuilder: (context, index) {
                    return NotificationCard(notification: list[index]);
                  },
                ),
              ),
      ),
    );
  }
}
