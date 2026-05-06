import 'package:flutter/material.dart';
import '../game/models.dart';

class GemWidget extends StatelessWidget {
  final Gem? gem;

  const GemWidget({super.key, required this.gem});

  @override
  Widget build(BuildContext context) {
    if (gem == null) {
      return const SizedBox.shrink();
    }

    return AnimatedScale(
      scale: gem!.isMatched ? 0.0 : 1.0,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInBack,
      child: AnimatedOpacity(
        opacity: gem!.isMatched ? 0.0 : 1.0,
        duration: const Duration(milliseconds: 200),
        child: Padding(
          padding: const EdgeInsets.all(4.0),
          child: _buildShape(gem!.type),
        ),
      ),
    );
  }

  Widget _buildShape(int type) {
    switch (type) {
      case 0:
        return const Icon(Icons.pentagon, color: Colors.redAccent, size: 36);
      case 1:
        return const Icon(Icons.hexagon, color: Colors.yellowAccent, size: 36);
      case 2:
        return const Icon(Icons.diamond, color: Colors.cyanAccent, size: 36);
      case 3:
        return const Icon(Icons.star, color: Colors.lightBlueAccent, size: 36);
      case 4:
        return const Icon(Icons.change_history, color: Colors.greenAccent, size: 36);
      case 5:
        return const Icon(Icons.circle, color: Colors.purpleAccent, size: 32);
      default:
        return const SizedBox.shrink();
    }
  }
}
