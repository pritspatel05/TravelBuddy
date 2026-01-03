import 'package:flutter/material.dart';

class Privacypage extends StatelessWidget {
  const Privacypage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF4F6FA),
      appBar: AppBar(title: const Text("Privacy Policy"), centerTitle: true),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          /// 🔐 HEADER CARD
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: const [
                Icon(
                  Icons.privacy_tip_outlined,
                  size: 50,
                  color: Colors.blueAccent,
                ),
                SizedBox(height: 10),
                Text(
                  "Your Privacy Matters",
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 6),
                Text(
                  "We respect your privacy and are committed to protecting your personal data.",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          /// 📄 POLICY SECTIONS
          section(
            title: "1. Information We Collect",
            content:
                "We may collect basic information such as your name, email address, "
                "and usage data to improve app functionality and user experience.",
          ),

          section(
            title: "2. How We Use Your Information",
            content:
                "Your information is used to provide better services, personalize content, "
                "and improve app performance. We do not sell your personal data.",
          ),

          section(
            title: "3. Location Data",
            content:
                "TravelBuddy may use location data to show nearby places, hotels, food, "
                "and adventures. Location access is optional and can be disabled anytime.",
          ),

          section(
            title: "4. Data Security",
            content:
                "We use Firebase services to securely store data. Reasonable security "
                "measures are applied to protect your information.",
          ),

          section(
            title: "5. Third-Party Services",
            content:
                "We may use third-party services such as Google Maps and Firebase "
                "which follow their own privacy policies.",
          ),

          section(
            title: "6. User Rights",
            content:
                "You can request deletion of your data or contact us for any privacy-related concerns.",
          ),

          section(
            title: "7. Changes to This Policy",
            content:
                "We may update this Privacy Policy from time to time. Any changes will be reflected here.",
          ),

          const SizedBox(height: 30),

          /// ℹ️ FOOTER
          Center(
            child: Text(
              "TravelBuddy • Privacy Policy • v1.0.0",
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ),
        ],
      ),
    );
  }

  /// 🔹 SECTION WIDGET
  section({required String title, required String content}) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(content, style: const TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}
