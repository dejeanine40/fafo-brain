import 'package:flutter/material.dart';

class FafoSisterMessage extends StatelessWidget {
  final String text;
  const FafoSisterMessage({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.amber.withOpacity(0.1),
        border: const Border(left: BorderSide(color: Colors.amber, width: 4)),
      ),
      child: Text(
        text,
        style: const TextStyle(color: Colors.white, fontSize: 16, height: 1.5),
      ),
    );
  }
}

class FafoActionBox extends StatelessWidget {
  final List<String> steps;
  const FafoActionBox({super.key, required this.steps});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("DO THIS NEXT", style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          ...steps.map((step) => Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.amber, size: 16),
                const SizedBox(width: 10),
                Expanded(child: Text(step, style: const TextStyle(color: Colors.white70))),
              ],
            ),
          )),
        ],
      ),
    );
  }
}