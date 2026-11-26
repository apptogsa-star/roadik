import 'package:flutter/material.dart';

class RoadikAuthBackground extends StatelessWidget {
  final Widget child;

  const RoadikAuthBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF0F1219),
            Color(0xFF090A0E),
          ],
        ),
      ),
      child: SafeArea(child: child),
    );
  }
}
