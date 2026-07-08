import 'package:flutter/material.dart';

class MapMenuButton extends StatelessWidget {
  const MapMenuButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 16,
      left: 16,

      child: Align(
        alignment: Alignment.topLeft,
        child: Builder(
          builder: (context) {
            return Material(
              elevation: 6,
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () {
                  Scaffold.of(context).openDrawer();
                },
                child: const SizedBox(
                  width: 52,
                  height: 52,
                  child: Icon(Icons.menu),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
