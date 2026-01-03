import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'login_page.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'aboutApp.dart';
import 'notificationPage.dart';
import 'helpPage.dart';
import 'privacyPage.dart';
// import 'languagePage.dart';
// final GoogleSignIn googleSignIn = GoogleSignIn();

class TravelProfilePage extends StatefulWidget {
  final File? profileImage;
  final String userName;
  final String email;
  final Function() pickFromCamera;
  final Function() pickFromGallery;
  final Function(String name) onProfileUpdated;
  const TravelProfilePage({
    super.key,
    required this.profileImage,
    required this.userName,
    required this.email,
    required this.pickFromCamera,
    required this.pickFromGallery,
    required this.onProfileUpdated,
  });

  @override
  State<TravelProfilePage> createState() => TravelProfilePageState();
}

class TravelProfilePageState extends State<TravelProfilePage> {
  late String currentName;
  late String currentEmail;

  @override
  void initState() {
    super.initState();

    final user = FirebaseAuth.instance.currentUser;

    currentName = user?.displayName ?? "Guest";
    currentEmail = user?.email ?? "";
  }

  final GoogleSignIn googleSignIn = GoogleSignIn();

  Future<void> logout(BuildContext context) async {
    try {
      await FirebaseAuth.instance.signOut();

      try {
        await googleSignIn.signOut();
      } catch (_) {}
      try {
        await googleSignIn.disconnect();
      } catch (_) {}

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginPage()),
        (_) => false,
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Logout failed: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF5F6FA),

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        centerTitle: true,
        automaticallyImplyLeading: false,
        title: const Text(
          "Account",
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
      ),

      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(20),
              margin: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => changePhotoSheet(context),
                    child: CircleAvatar(
                      radius: 40,
                      backgroundImage: widget.profileImage != null
                          ? FileImage(widget.profileImage!)
                          : const AssetImage("assets/images/log.webp")
                                as ImageProvider,
                    ),
                  ),

                  const SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          currentName,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          currentEmail,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade700,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // EDIT BUTTON
                  GestureDetector(
                    onTap: () => showEditProfileSheet(context),
                    child: const Icon(
                      Icons.edit,
                      color: Colors.blueAccent,
                      size: 24,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            sectionHeader("Settings"),

            Column(
              children: [
                quickTile(
                  Icons.notifications_none,
                  "Notifications",
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => NotificationPage(),
                      ),
                    );
                  },
                ),

                // quickTile(
                //   Icons.language,
                //   "Language",
                //   onTap: () {
                //     Navigator.push(
                //       context,
                //       MaterialPageRoute(builder: (_) => const LanguagePage()),
                //     );
                //   },
                // ),
                quickTile(
                  Icons.info_outline,
                  "About App",
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const AboutAppPage()),
                    );
                  },
                ),

                quickTile(
                  Icons.privacy_tip_outlined,
                  "Privacy Policy",
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const Privacypage()),
                    );
                  },
                ),

                quickTile(
                  Icons.help_outline,
                  "Help & Support",
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => HelpPage()),
                    );
                  },
                ),
              ],
            ),

            const SizedBox(height: 25),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () => logout(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red.shade600,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                  ),
                  child: const Text(
                    "Logout",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  // ---------------- SECTION HEADER ----------------
  Widget sectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 20, bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 15,
          color: Colors.black54,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  // ---------------- TILE ----------------
  Widget quickTile(IconData icon, String title, {required VoidCallback onTap}) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap, // 👈 tap anywhere (row + arrow)
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Icon(icon, size: 26, color: Colors.blueAccent),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  // ---------------- PHOTO SHEET ----------------
  void changePhotoSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              photoOption(
                context,
                Icons.camera_alt,
                "Camera",
                widget.pickFromCamera,
              ),
              photoOption(
                context,
                Icons.photo,
                "Gallery",
                widget.pickFromGallery,
              ),
            ],
          ),
        );
      },
    );
  }

  // ---------------- PHOTO OPTION ----------------
  Widget photoOption(
    BuildContext context,
    IconData icon,
    String label,
    Function onTap,
  ) {
    return GestureDetector(
      onTap: () {
        Navigator.pop(context);
        onTap();
      },
      child: Column(
        children: [
          CircleAvatar(
            radius: 35,
            backgroundColor: Colors.blueAccent.withOpacity(0.1),
            child: Icon(icon, color: Colors.blueAccent),
          ),
          const SizedBox(height: 8),
          Text(label),
        ],
      ),
    );
  }

  void showEditProfileSheet(BuildContext context) {
    TextEditingController nameCtrl = TextEditingController(text: currentName);
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  "Edit Profile",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 20),

                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                    labelText: "Your Name",
                    border: OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 15),

                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () async {
                      final newName = nameCtrl.text.trim();
                      if (newName.isEmpty) return;

                      try {
                        final user = FirebaseAuth.instance.currentUser;
                        if (user == null) return;

                        // 1️⃣ Update Firebase Auth
                        await user.updateDisplayName(newName);
                        await user.reload();

                        // 2️⃣ Update Firestore
                        await FirebaseFirestore.instance
                            .collection("users")
                            .doc(user.uid)
                            .update({
                              "name": newName,
                              "updatedAt": FieldValue.serverTimestamp(),
                            });

                        // 3️⃣ Update UI
                        setState(() {
                          currentName = newName;
                        });

                        // 4️⃣ Notify parent
                        widget.onProfileUpdated(newName);

                        Navigator.pop(context);
                      } catch (e) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Failed to update name"),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    },

                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blueAccent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                    ),
                    child: const Text(
                      "Save Changes",
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
