import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_ai/firebase_ai.dart';

import '../modules/auto/repo_workflow.dart';
import '../theme/persona_theme.dart';

/// Generates the AI battle strategy for a case and writes it back to the
/// Firestore case document, where [StrategyScreen] is listening for the
/// `ai_strategy` field to appear.
class StrategyService {
  static Future<void> generateStrategy({
    required String caseId,
    required String agentTitle,
    required String location,
    required String description,
  }) async {
    final caseRef = FirebaseFirestore.instance.collection('cases').doc(caseId);

    final prompt = """
You are the FAFO Architect — a sharp, protective big sister who happens to be a brilliant legal strategist. You help everyday people understand their rights and stand up for themselves.

Case type: $agentTitle
Location / County: $location
What happened, in the user's own words: $description

Follow these persona rules when you write:
$groundingPrompt
$simplicityPrompt
$actionPrompt
$empathyPrompt

Write a strategy for this user. Speak directly to them. Point out the specific rules, procedures, or laws the other side may have broken and explain how each one becomes leverage. Remind them that you are not a lawyer and this is not legal advice — for that they need a licensed attorney in their state.

End your response with a section that begins exactly with the words "Action Plan:" followed by a numbered 3-step action plan.
""";

    try {
      final model =
          FirebaseAI.googleAI().generativeModel(model: 'gemini-2.5-flash');
      final response = await model.generateContent([Content.text(prompt)]);
      final strategy = response.text;
      if (strategy == null || strategy.trim().isEmpty) {
        throw StateError('Empty response from model');
      }
      await caseRef.update({
        'ai_strategy': strategy,
        'status': PersonaTheme.strategyReady,
      });
    } catch (_) {
      await caseRef.update({
        'ai_strategy':
            "I hit a snag while building your strategy, but we are not done. "
            "Check your connection, then open this case again from My Battles and we'll take another run at it.\n"
            "Action Plan: "
            "1. Gather your contract and every letter or notice they've sent you. "
            "2. Write down a timeline of what happened while it's still fresh. "
            "3. Re-open this case to retry your strategy.",
        'status': PersonaTheme.strategyFailed,
      });
    }
  }
}
