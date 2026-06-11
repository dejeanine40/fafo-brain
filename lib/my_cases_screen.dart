import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'strategy_screen.dart';
import 'package:intl/intl.dart';

class MyCasesScreen extends StatelessWidget {
  const MyCasesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("MY BATTLES"),
        backgroundColor: Colors.black,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('cases')
            .where('userId',
                isEqualTo: FirebaseAuth.instance.currentUser?.uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Colors.amber)));
          }
          if (snapshot.hasError) {
            return const Center(child: Text("Error loading cases.", style: TextStyle(color: Colors.red)));
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("You have no active battles.", style: TextStyle(color: Colors.white70)));
          }

          // Sort newest first on the client so the query doesn't require a
          // composite Firestore index. Docs with a pending server timestamp
          // are the most recent, so they sort to the top.
          final cases = snapshot.data!.docs.toList()
            ..sort((a, b) {
              final ta = (a.data() as Map<String, dynamic>)['timestamp'] as Timestamp?;
              final tb = (b.data() as Map<String, dynamic>)['timestamp'] as Timestamp?;
              if (ta == null) return tb == null ? 0 : -1;
              if (tb == null) return 1;
              return tb.compareTo(ta);
            });

          return ListView.builder(
            itemCount: cases.length,
            itemBuilder: (context, index) {
              final caseDoc = cases[index];
              final caseData = caseDoc.data() as Map<String, dynamic>;
              final agentId = caseData['agentId'] as String? ?? 'Unknown';
              final status = caseData['status'] as String? ?? 'Processing...';
              final timestamp = caseData['timestamp'] as Timestamp?;
              final formattedDate = timestamp != null
                  ? DateFormat.yMMMd().add_jm().format(timestamp.toDate())
                  : 'No date';

              return Card(
                color: Colors.grey[900],
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                shape: RoundedRectangleBorder(
                  side: const BorderSide(color: Colors.white24, width: 1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: ListTile(
                  title: Text(
                    agentId.replaceAll('_', ' ').toUpperCase(),
                    style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    "Status: $status\n$formattedDate",
                    style: const TextStyle(color: Colors.white70),
                  ),
                  isThreeLine: true,
                  trailing: const Icon(Icons.arrow_forward_ios, color: Colors.amber, size: 16),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => StrategyScreen(caseId: caseDoc.id),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
