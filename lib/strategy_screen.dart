import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'fafo_widgets.dart'; 
import 'theme/persona_theme.dart';

class StrategyScreen extends StatelessWidget {
  final String caseId;

  const StrategyScreen({super.key, required this.caseId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("YOUR STRATEGY"),
        backgroundColor: Colors.black,
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance.collection('cases').doc(caseId).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting || !snapshot.hasData || snapshot.data == null) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Colors.amber)),
                  SizedBox(height: 20),
                  Text(PersonaTheme.buildingStrategy, style: TextStyle(color: Colors.white, fontSize: 18)),
                ],
              ),
            );
          }

          if (snapshot.hasError) {
            return const Center(child: Text("Error loading strategy. Please try again later.", style: TextStyle(color: Colors.red)));
          }

          final caseData = snapshot.data!.data() as Map<String, dynamic>?;

          if (caseData == null || !caseData.containsKey('ai_strategy')) {
             return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Colors.amber)),
                  SizedBox(height: 20),
                  Text(PersonaTheme.analyzingViolations, style: TextStyle(color: Colors.white, fontSize: 18)),
                ],
              ),
            );
          }

          final strategyText = caseData['ai_strategy'] as String;
          final statusMessage = caseData['status'] as String? ?? PersonaTheme.missionAccomplished;


          List<String> actionSteps = [];
          String mainMessage = strategyText;

          if (strategyText.contains("Action Plan:") || strategyText.contains("3-step action plan")) {
              final parts = strategyText.split(RegExp(r'Action Plan:|3-step action plan', caseSensitive: false));
              mainMessage = parts[0];
              if (parts.length > 1) {
                  actionSteps = parts[1].trim().split(RegExp(r'\d\.\s')).where((s) => s.isNotEmpty).map((s) => s.trim()).toList();
              }
          }


          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                 FafoSisterMessage(text: statusMessage),
                 const SizedBox(height: 20),
                 Text(mainMessage, style: const TextStyle(color: Colors.white70, fontSize: 16, height: 1.6)),
                 if(actionSteps.isNotEmpty) ...[
                    const SizedBox(height: 30),
                    FafoActionBox(steps: actionSteps)
                 ]
              ],
            ),
          );
        },
      ),
    );
  }
}