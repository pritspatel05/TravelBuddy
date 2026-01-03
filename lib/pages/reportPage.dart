import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ReportProblemPage extends StatefulWidget {
  const ReportProblemPage({super.key});

  @override
  State<ReportProblemPage> createState() => _ReportProblemPageState();
}

class _ReportProblemPageState extends State<ReportProblemPage> {
  final TextEditingController reportCtrl = TextEditingController();
  final DatabaseReference reportDb = FirebaseDatabase.instance.ref("reports");

  bool isSubmitting = false;

  @override
  void dispose() {
    reportCtrl.dispose();
    super.dispose();
  }

  void submitReport() async {
    if (reportCtrl.text.trim().isEmpty || isSubmitting) return;

    setState(() => isSubmitting = true);

    final user = FirebaseAuth.instance.currentUser;

    final id = reportDb.push().key!;
    await reportDb.child(id).set({
      "message": reportCtrl.text.trim(),
      "reportedAt": DateTime.now().toIso8601String(),
      "status": "pending",
      "userId": user?.uid ?? "anonymous",
      "userEmail": user?.email ?? "unknown",
      "userName": user?.displayName ?? "Unknown User",
    });

    setState(() => isSubmitting = false);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("✅ Report submitted successfully")),
    );

    Navigator.pop(context);
  }

  @override
  build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Report a Problem"),
        backgroundColor: Colors.red,
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Icon(Icons.report_problem, size: 80, color: Colors.red),
            const SizedBox(height: 20),
            TextField(
              controller: reportCtrl,
              maxLines: 5,
              decoration: const InputDecoration(
                hintText: "Describe your issue...",
                border: OutlineInputBorder(),
              ),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: isSubmitting ? null : submitReport,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                child: isSubmitting
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        "Submit Report",
                        style: TextStyle(fontSize: 16),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
