import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class EmailSupportPage extends StatelessWidget {
  const EmailSupportPage({super.key});

  Future<void> openEmail() async {
    final uri = Uri(
      scheme: 'mailto',
      path: 'pritamdabasiya@gmail.com',
      query: 'subject=TravelBuddy Support',
    );
    await launchUrl(uri);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Email Support")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.email_outlined, size: 60, color: Colors.blue),
            const SizedBox(height: 16),
            const Text(
              "Contact via Email",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text(
              "For any queries, feedback, or issues, please contact us via email.",
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 20),

            const Text(
              "Email:",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const Text("pritamdabasiya@gmail.com"),

            const Spacer(),

            ElevatedButton(
              onPressed: openEmail,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 52),
              ),
              child: const Text("Open Email App"),
            ),
          ],
        ),
      ),
    );
  }
}
