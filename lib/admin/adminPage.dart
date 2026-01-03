import 'package:flutter/material.dart';
import './hoteladminPage.dart.dart';
import './locationadminPage.dart';
import './foodadminPage.dart';
import './adventureadminPage.dart';
import './reportAdminPAge.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../pages/login_page.dart';

class AdminMainPage extends StatefulWidget {
  const AdminMainPage({super.key});

  @override
  State<AdminMainPage> createState() => AdminMainPageState();
}

class AdminMainPageState extends State<AdminMainPage> {
  int selectedIndex = 0;
  void logout(BuildContext context) async {
    await FirebaseAuth.instance.signOut();

    // 🔒 Remove admin from navigation stack
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  // ✅ Pages count = BottomNav items count (4)
  final List<Widget> pages = [
    HotelAdminPage(),
    LocationAdminPage(),
    FoodAdminPage(),
    AdventureAdminPage(),
    ReportsAdminPage(),
  ];

  void showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Logout"),
        content: const Text("Are you sure you want to logout?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              logout(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text("Logout"),
          ),
        ],
      ),
    );
  }

  String get title {
    switch (selectedIndex) {
      case 0:
        return "Hotel Admin";
      case 1:
        return "Location Admin";
      case 2:
        return "Food Admin";
      case 3:
        return "Adventure Admin";
      case 4:
        return "User Reports";
      default:
        return "Admin Panel";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF1F6FF),

      appBar: AppBar(
        title: Text(title),
        backgroundColor: const Color(0xff2196F3),
        centerTitle: true,

        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: "Logout",
            onPressed: () => showLogoutDialog(context),
          ),
        ],
      ),

      body: pages[selectedIndex],

      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed, // ⭐ REQUIRED for 4 tabs
        currentIndex: selectedIndex,
        selectedItemColor: const Color(0xff2196F3),
        unselectedItemColor: Colors.grey,
        onTap: (i) => setState(() => selectedIndex = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.hotel), label: "Hotels"),
          BottomNavigationBarItem(
            icon: Icon(Icons.location_on),
            label: "Locations",
          ),
          BottomNavigationBarItem(icon: Icon(Icons.fastfood), label: "Food"),
          BottomNavigationBarItem(icon: Icon(Icons.hiking), label: "Adventure"),
          BottomNavigationBarItem(
            icon: Icon(Icons.report_problem),
            label: "Reports",
          ),
        ],
      ),
    );
  }
}
