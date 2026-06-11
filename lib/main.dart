import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' hide EmailAuthProvider;
import 'package:firebase_ui_auth/firebase_ui_auth.dart';
import 'package:firebase_ui_oauth_google/firebase_ui_oauth_google.dart';
import 'firebase_options.dart';
import 'fafo_widgets.dart';
import 'services/strategy_service.dart';
import 'strategy_screen.dart';
import 'my_cases_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const FaFoApp());
}

class FaFoApp extends StatelessWidget {
  const FaFoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'FAFO Architect',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Colors.black,
        primaryColor: const Color(0xFFD4AF37),
        colorScheme: const ColorScheme.dark(primary: Color(0xFFD4AF37)),
      ),
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          return const DashboardPage();
        }
        return SignInScreen(
          providers: [
            EmailAuthProvider(),
            GoogleProvider(
                // On Android the client id comes from google-services.json,
                // so an empty string here is fine.
                clientId: kIsWeb
                    ? DefaultFirebaseOptions.currentPlatform.appId
                    : DefaultFirebaseOptions.currentPlatform.iosClientId ?? ''),
          ],
        );
      },
    );
  }
}

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  final List<Map<String, dynamic>> legalAgents = const [
    {'id': 'illegal_repo', 'title': 'Illegal Repo', 'icon': Icons.car_repair, 'color': Colors.amber},
    {'id': 'eviction_defense', 'title': 'Eviction Defense', 'icon': Icons.home_work, 'color': Colors.amber},
    {'id': 'debt_collection', 'title': 'Debt Collection', 'icon': Icons.money_off, 'color': Colors.amber},
    {'id': 'child_support', 'title': 'Child Support', 'icon': Icons.family_restroom, 'color': Colors.amber},
    {'id': 'bankruptcy', 'title': 'Bankruptcy', 'icon': Icons.account_balance, 'color': Colors.amber},
    {'id': 'probate_&_wills', 'title': 'Probate & Wills', 'icon': Icons.gavel, 'color': Colors.amber},
    {'id': 'traffic_tickets', 'title': 'Traffic Tickets', 'icon': Icons.confirmation_number, 'color': Colors.amber},
    {'id': 'criminal_defense', 'title': 'Criminal Defense', 'icon': Icons.security, 'color': Colors.amber},
    {'id': 'personal_injury', 'title': 'Personal Injury', 'icon': Icons.medical_services, 'color': Colors.amber},
    {'id': 'small_claims', 'title': 'Small Claims', 'icon': Icons.balance, 'color': Colors.amber},
    {'id': 'dui/dwi', 'title': 'DUI/DWI', 'icon': Icons.no_drinks, 'color': Colors.amber},
    {'id': 'employment_law', 'title': 'Employment Law', 'icon': Icons.work_history, 'color': Colors.amber},
    {'id': 'real_estate', 'title': 'Real Estate', 'icon': Icons.apartment, 'color': Colors.amber},
    {'id': 'immigration', 'title': 'Immigration', 'icon': Icons.public, 'color': Colors.amber},
    {'id': 'family_law', 'title': 'Family Law', 'icon': Icons.people, 'color': Colors.amber},
    {'id': 'tax_law', 'title': 'Tax Law', 'icon': Icons.request_quote, 'color': Colors.amber},
    {'id': 'contracts', 'title': 'Contracts', 'icon': Icons.description, 'color': Colors.amber},
    {'id': 'civil_rights', 'title': 'Civil Rights', 'icon': Icons.record_voice_over, 'color': Colors.amber},
    {'id': 'social_security', 'title': 'Social Security', 'icon': Icons.contact_page, 'color': Colors.amber},
    {'id': 'intellectual_property', 'title': 'Intellectual Property', 'icon': Icons.lightbulb, 'color': Colors.amber},
  ];

  void _startAgent(BuildContext context, String agentId, String title) {
    final locationController = TextEditingController();
    final descriptionController = TextEditingController();
    final isRepo = agentId == 'illegal_repo';

    final sisterIntro = isRepo
        ? "I know your heart dropped when you saw that empty space where your car was. It’s a violation of your peace, and it makes sense that you’re feeling angry and overwhelmed right now. But listen to me: the banks have rules they have to follow, and if they cut corners, we're going to use that to get your leverage back."
        : "Take a breath. Whatever they hit you with, there are rules they had to follow to do it — and if they cut corners, that becomes our leverage. Tell me what happened, and we'll build your strategy together.";

    final keyQuestion = isRepo
        ? "Let’s look for a 'Breach of Peace.' In plain English: Did the repo agent do anything aggressive or take the car from a private, locked space?"
        : "In plain English: What happened, and what outcome do you want to walk away with?";

    final descriptionLabel = isRepo
        ? "Where was the car parked? (e.g. My driveway, a closed garage, Walmart lot)"
        : "Describe what happened in your own words";

    final firstSteps = isRepo
        ? const [
            "Find your original contract (we need to check the 'Default' clause).",
            "Don't call the bank yet—they will try to record you saying something they can use later.",
            "Take a photo of the area where the car was taken, especially if there are broken locks or gate damage."
          ]
        : const [
            "Gather every letter, notice, or contract they've sent you—dates matter.",
            "Don't call the other side yet—anything you say can be used against you later.",
            "Write down a timeline of events while it's still fresh in your memory."
          ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.black,
      shape: const RoundedRectangleBorder(
        side: BorderSide(color: Colors.amber, width: 2),
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) => SingleChildScrollView(
          controller: scrollController,
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("STRATEGY: $title", style: const TextStyle(color: Colors.amber, fontSize: 24, fontWeight: FontWeight.bold)),
              const Divider(color: Colors.amber),
              const SizedBox(height: 20),
              
              FafoSisterMessage(text: sisterIntro),

              Text(
                keyQuestion,
                style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w500),
              ),
              
              const SizedBox(height: 20),
              
              TextField(
                controller: locationController,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: "Location / County",
                  labelStyle: const TextStyle(color: Colors.white54),
                  enabledBorder: const OutlineInputBorder(borderSide: BorderSide(color: Colors.white24)),
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: descriptionController,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: descriptionLabel,
                  labelStyle: const TextStyle(color: Colors.white54),
                  enabledBorder: const OutlineInputBorder(borderSide: BorderSide(color: Colors.white24)),
                ),
              ),

              const SizedBox(height: 30),

              FafoActionBox(steps: firstSteps),
              
              const SizedBox(height: 30),
              
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.amber),
                  onPressed: () async {
                      if (locationController.text.isNotEmpty && descriptionController.text.isNotEmpty) {
                        final newCase = await FirebaseFirestore.instance.collection('cases').add({
                          'agentId': agentId,
                          'userId': FirebaseAuth.instance.currentUser?.uid,
                          'data': {
                            'location': locationController.text,
                            'description': descriptionController.text,
                          },
                          'status': 'Processing',
                          'timestamp': FieldValue.serverTimestamp(),
                        });
                        // Fire-and-forget: writes ai_strategy back to the case
                        // doc, which StrategyScreen is streaming.
                        StrategyService.generateStrategy(
                          caseId: newCase.id,
                          agentTitle: title,
                          location: locationController.text,
                          description: descriptionController.text,
                        );
                        if (!context.mounted) return;
                        Navigator.pop(context); // Close the modal
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => StrategyScreen(caseId: newCase.id),
                          ),
                        );
                      }
                    },
                  child: const Text("GENERATE MY STRATEGY", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text(
          "FAFO ARCHITECT",
          style: TextStyle(
            color: Color(0xFFD4AF37),
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.history, color: Colors.amber),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const MyCasesScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => FirebaseAuth.instance.signOut(),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "SELECT YOUR BATTLE",
              style: TextStyle(
                fontSize: 16,
                color: Colors.white70,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: legalAgents.length,
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 170,
                  mainAxisSpacing: 15,
                  crossAxisSpacing: 15,
                  childAspectRatio: 1.0,
                ),
                itemBuilder: (context, index) {
                  final agent = legalAgents[index];
                  return InkWell(
                    onTap: () => _startAgent(context, agent['id'], agent['title']),
                    child: Card(
                      color: Colors.black,
                      shape: RoundedRectangleBorder(
                        side: const BorderSide(color: Colors.amber, width: 2),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(agent['icon'], color: Colors.amber, size: 40),
                          const SizedBox(height: 10),
                          Text(
                            agent['title'],
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
