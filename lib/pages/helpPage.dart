import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:url_launcher/url_launcher.dart';
import 'reportPage.dart';
import 'emailPAge.dart';
import 'callPage.dart';

class HelpPage extends StatelessWidget {
  HelpPage({super.key});

  final DatabaseReference reportDb = FirebaseDatabase.instance.ref("reports");

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF4F6FA),
      appBar: AppBar(title: Text("Help & Support")),

      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          /// 🌍 APP INFO
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: const [
                Icon(Icons.travel_explore, size: 50, color: Colors.blueAccent),
                SizedBox(height: 10),
                Text(
                  "TravelBuddy",
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 6),
                Text(
                  "Your smart travel companion for discovering places, hotels, food & adventures.",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          /// ❓ FAQs
          sectionTitle("Frequently Asked Questions"),
          faqTile(
            "How to explore locations?",
            "Go to Home → Locations → Tap any place to see details.",
          ),
          faqTile(
            "How to save favorite places?",
            "Tap the ❤️ icon on any hotel or location to save it.",
          ),
          faqTile(
            "How to use Google Login?",
            "On login screen, tap 'Login with Google' for quick access.",
          ),
          faqTile(
            "How admin panel works?",
            "Admin users can add & manage locations, hotels, foods & adventures.",
          ),

          const SizedBox(height: 20),

          /// 📞 CONTACT SUPPORT
          sectionTitle("Contact Support"),

          actionTile(
            icon: Icons.email_outlined,
            title: "Email Support",
            subtitle: "pritamdabasiya@gmail.com",
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const EmailSupportPage()),
              );
            },
          ),

          actionTile(
            icon: Icons.phone_outlined,
            title: "Call Support",
            subtitle: "+91 98246 53806",
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CallSupportPage()),
              );
            },
          ),

          actionTile(
            icon: Icons.report_problem_outlined,
            title: "Report a Problem",
            subtitle: "Send issue to admin",
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => ReportProblemPage()),
              );
            },
          ),
          const SizedBox(height: 30),

          Center(
            child: Text(
              "App Version 1.0.0",
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ),
        ],
      ),
    );
  }

  // ================= ACTIONS =================

  /// 📧 EMAIL CONFIRM
  void confirmEmail(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Contact Support"),
        content: const Text("Do you want to send an email to support?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              openEmail();
            },
            child: const Text("Send Email"),
          ),
        ],
      ),
    );
  }

  /// 📧 OPEN EMAIL APP
  Future<void> openEmail() async {
    final uri = Uri(
      scheme: 'mailto',
      path: 'pritamdabasiya@gmail.com',
      query: 'subject=TravelBuddy Support',
    );
    await launchUrl(uri);
  }

  /// 📞 CALL CONFIRM
  void confirmCall(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Call Support"),
        content: const Text("Do you want to call support now?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              makeCall();
            },
            child: const Text("Call"),
          ),
        ],
      ),
    );
  }

  /// 📞 OPEN DIALER
  Future<void> makeCall() async {
    final uri = Uri(scheme: 'tel', path: '9824653806');
    await launchUrl(uri);
  }

  /// 📝 REPORT ISSUE (STORED IN FIREBASE)
  void openReportDialog(BuildContext context) {
    final TextEditingController reportCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Report a Problem"),
        content: TextField(
          controller: reportCtrl,
          maxLines: 4,
          decoration: const InputDecoration(
            hintText: "Describe your issue...",
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () async {
              if (reportCtrl.text.trim().isEmpty) return;

              final id = reportDb.push().key!;
              await reportDb.child(id).set({
                "message": reportCtrl.text.trim(),
                "time": DateTime.now().toIso8601String(),
                "status": "pending",
              });

              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("✅ Report submitted")),
              );
            },
            child: const Text("Submit"),
          ),
        ],
      ),
    );
  }

  // ================= UI HELPERS =================

  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        title,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget faqTile(String question, String answer) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: ExpansionTile(
        title: Text(question),
        children: [
          Padding(
            padding: const EdgeInsets.all(14),
            child: Text(answer, style: const TextStyle(color: Colors.grey)),
          ),
        ],
      ),
    );
  }

  Widget actionTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: ListTile(
        leading: Icon(icon, color: Colors.blueAccent),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }
}
