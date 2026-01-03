import 'package:flutter/material.dart';

const bgColor = Color(0xffF4F6FA);
const primaryColor = Color(0xff5C3DFF);

class AboutAppPage extends StatelessWidget {
  const AboutAppPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(title: const Text("About TravelBuddy"), centerTitle: true),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          /// 🌍 APP LOGO & INFO
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: const [
                Icon(Icons.travel_explore, size: 60, color: primaryColor),
                SizedBox(height: 12),
                Text(
                  "TravelBuddy",
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 6),
                Text(
                  "Your Smart Travel Companion",
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          /// 📖 ABOUT DESCRIPTION
          sectionTitle("About the App"),
          infoCard(
            "TravelBuddy helps you explore beautiful locations, discover hotels, food places, and exciting adventures all in one app. "
            "It is designed to make travel planning simple, fast, and enjoyable.",
          ),

          const SizedBox(height: 16),

          /// 🚀 FEATURES
          sectionTitle("Key Features"),
          featureTile("📍 Explore Locations with details"),
          featureTile("🏨 Find Hotels & Restaurants"),
          featureTile("🍽 Discover Food Places"),
          featureTile("🎒 Adventure Activities"),
          featureTile("❤️ Save Favorites"),
          featureTile("🛠 Admin Panel for Management"),

          const SizedBox(height: 20),

          /// 👨‍💻 DEVELOPER INFO
          sectionTitle("Developer"),
          infoCard(
            "Developed by Pritam Dabasiya\n"
            "Built using Flutter & Firebase\n"
            "Designed for smooth performance and clean UI.",
          ),

          const SizedBox(height: 30),

          /// ℹ️ VERSION
          Center(
            child: Text(
              "Version 1.0.0",
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ),
        ],
      ),
    );
  }

  // ================= WIDGETS =================

  sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
    );
  }

  infoCard(String text) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        text,
        style: const TextStyle(fontSize: 14, color: Colors.black87),
      ),
    );
  }

  featureTile(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          const Icon(Icons.check_circle, color: primaryColor, size: 20),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 15))),
        ],
      ),
    );
  }
}
