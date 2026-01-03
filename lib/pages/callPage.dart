import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class CallSupportPage extends StatelessWidget {
  const CallSupportPage({super.key});

  Future<void> makeCall() async {
    final uri = Uri(scheme: 'tel', path: '9824653806');
    await launchUrl(uri);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Call Support")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.phone_outlined, size: 60, color: Colors.green),
            const SizedBox(height: 16),
            const Text(
              "Talk to Support",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text(
              "Call us directly for urgent help and support.",
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 20),

            const Text(
              "Phone Number:",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const Text("+91 98246 53806"),

            const Spacer(),

            ElevatedButton(
              onPressed: makeCall,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 52),
              ),
              child: const Text("Call Now"),
            ),
          ],
        ),
      ),
    );
  }
}
