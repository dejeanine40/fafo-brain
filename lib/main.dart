import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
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
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            return const DashboardPage();
          }
          return const LoginPage();
        },
      ),
    );
  }
}

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ElevatedButton(
          onPressed: () async {
            GoogleAuthProvider authProvider = GoogleAuthProvider();
            await FirebaseAuth.instance.signInWithPopup(authProvider);
          },
          child: const Text("Sign in with Google"),
        ),
      ),
    );
  }
}

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final List<Map<String, dynamic>> agents = [
    {'id': 'eviction_ga', 'title': 'Eviction Defense', 'region': 'GA', 'icon': Icons.home_work},
    {'id': 'housing_habitability', 'title': 'Housing Habitability', 'region': 'USA', 'icon': Icons.plumbing},
    {'id': 'portal_lockout', 'title': 'Portal Lockouts', 'region': 'USA', 'icon': Icons.vpn_key_off},
    {'id': 'utility_shutoff', 'title': 'Utility Shutoffs', 'region': 'USA', 'icon': Icons.power_off},
    {'id': 'credit_609', 'title': 'Credit Repair (609)', 'region': 'USA', 'icon': Icons.credit_score},
    {'id': 'bank_freeze', 'title': 'Bank Account Freeze', 'region': 'USA', 'icon': Icons.account_balance},
    {'id': 'repo_defense', 'title': 'Illegal Repossession', 'region': 'USA', 'icon': Icons.car_repair},
    {'id': 'dealer_fraud', 'title': 'Auto Dealer Fraud', 'region': 'USA', 'icon': Icons.sell},
    {'id': 'predatory_towing', 'title': 'Predatory Towing', 'region': 'USA', 'icon': Icons.local_shipping},
    {'id': 'consumer_fraud', 'title': 'Consumer Fraud', 'region': 'USA', 'icon': Icons.gavel},
    {'id': 'telecom_abuse', 'title': 'Telecom Abuses', 'region': 'USA', 'icon': Icons.phonelink_erase},
    {'id': 'wage_theft', 'title': 'Wage Theft Claims', 'region': 'USA', 'icon': Icons.payments},
    {'id': 'employment_violations', 'title': 'Employment Violations', 'region': 'USA', 'icon': Icons.work_history},
    {'id': 'police_misconduct', 'title': 'Police Misconduct', 'region': 'USA', 'icon': Icons.policy},
    {'id': 'public_records', 'title': 'Public Records/FOIA', 'region': 'USA', 'icon': Icons.folder_shared},
    {'id': 'ada_504_failure', 'title': 'ADA/504 Failures', 'region': 'USA', 'icon': Icons.accessible},
    {'id': 'ssi_ssdi_appeal', 'title': 'SSI/SSDI Appeals', 'region': 'USA', 'icon': Icons.assignment_ind},
    {'id': 'family_law_intake', 'title': 'Family Law Intake', 'region': 'USA', 'icon': Icons.family_restroom},
    {'id': 'identity_theft', 'title': 'Identity Theft', 'region': 'USA', 'icon': Icons.fingerprint},
    {'id': 'bankruptcy_prep', 'title': 'Bankruptcy Prep', 'region': 'USA', 'icon': Icons.money_off},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text("FAFO ARCHITECT", style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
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
            const Text("Select Legal Agent", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                ),
                itemCount: agents.length,
                itemBuilder: (context, index) {
                  final agent = agents[index];
                  return InkWell(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => IntakeScreen(agentId: agent['id'])),
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(agent['icon'], size: 40, color: Colors.teal),
                          const SizedBox(height: 12),
                          Text(agent['title'], 
                            textAlign: TextAlign.center, 
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                          Text(agent['region'], 
                            style: const TextStyle(fontSize: 10, color: Colors.teal)),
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

class IntakeScreen extends StatefulWidget {
  final String agentId;
  const IntakeScreen({super.key, required this.agentId});

  @override
  State<IntakeScreen> createState() => _IntakeScreenState();
}

class _IntakeScreenState extends State<IntakeScreen> {
  final _formKey = GlobalKey<FormState>();
  final Map<String, String> _formData = {};

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Intake: ${widget.agentId}")),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24.0),
          children: [
            const Text("Case Details", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 30),
            TextFormField(
              decoration: const InputDecoration(labelText: "Location/County", border: OutlineInputBorder()),
              onSaved: (v) => _formData['location'] = v ?? '',
            ),
            const SizedBox(height: 20),
            TextFormField(
              decoration: const InputDecoration(labelText: "Description of Issue", border: OutlineInputBorder()),
              maxLines: 3,
              onSaved: (v) => _formData['description'] = v ?? '',
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: () async {
                _formKey.currentState!.save();
                await FirebaseFirestore.instance.collection('cases').add({
                  'agentId': widget.agentId,
                  'data': _formData,
                  'status': 'Processing',
                  'disclaimer': 'FAFO Non-Lawyer Disclaimer active.',
                  'timestamp': FieldValue.serverTimestamp(),
                });
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Processing legal strategy...")),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.teal, 
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 50),
              ),
              child: const Text("GENERATE LEGAL STRATEGY"),
            ),
          ],
        ),
      ),
    );
  }
}
// END OF FILE - FAFO CORE V2