import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'providers/history_provider.dart';
import 'widgets/ride_card.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(historyProvider);

    return Scaffold(
      backgroundColor: const Color(0xffF7F7F7),

      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text("Ride History"),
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
      ),
      body: history.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: Color(0xFFFD8A37)),
        ),

        error: (error, stack) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,

            children: [
              const Text("Unable to load history"),

              ElevatedButton(
                onPressed: () {
                  ref.refresh(historyProvider);
                },

                child: const Text("Retry"),
              ),
            ],
          ),
        ),

        data: (rides) => rides.isEmpty
            ? const Center(child: Text("No rides found"))
            : RefreshIndicator(
                color: const Color(0xFFFD8A37),

                onRefresh: () async {
                  ref.refresh(historyProvider);
                },

                child: ListView(
                  padding: const EdgeInsets.only(top: 8, bottom: 16),
                  children: [
                    const Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: Text(
                        "Recent Rides",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                    ...rides.map((ride) => RideCard(ride: ride)),
                  ],
                ),
              ),
      ),
    );
  }
}
