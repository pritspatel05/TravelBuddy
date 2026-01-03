import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:intl/intl.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../details/locationDetailsPage.dart';
import '../details/hotelDetailsPage.dart';
import '../details/foodDetailsPage.dart';
import '../details/adventureDetailsPage.dart';
import '../models/food_model.dart';
import '../models/hotel_model.dart';
import '../models/adventure_model.dart';
import '../models/location_model.dart';

const bgColor = Color(0xffF4F6FA);
const primaryColor = Color(0xff5C3DFF);

class NotificationPage extends StatefulWidget {
  const NotificationPage({super.key});

  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage> {
  final DatabaseReference notifyDb = FirebaseDatabase.instance.ref(
    "notifications",
  );

  late final String uid;

  @override
  void initState() {
    super.initState();
    uid = FirebaseAuth.instance.currentUser!.uid;
    markAllAsRead();
  }

  /// ✅ MARK ALL NOTIFICATIONS AS READ
 void markAllAsRead() async {
    final snapshot = await notifyDb.get();

    if (!snapshot.exists || snapshot.value is! Map) return;

    final data = snapshot.value as Map;

    for (final entry in data.entries) {
      final key = entry.key;
      final value = entry.value;

      if (value is Map) {
        final Map readBy = value["readBy"] ?? {};

        if (readBy[uid] != true) {
          await notifyDb.child(key).child("readBy").update({uid: true});
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(title: const Text("Notifications"), centerTitle: true),
      body: StreamBuilder<DatabaseEvent>(
        stream: notifyDb.onValue,
        builder: (context, snapshot) {
          if (!snapshot.hasData || snapshot.data!.snapshot.value == null) {
            return const Center(child: Text("No notifications yet"));
          }

          final raw = snapshot.data!.snapshot.value;

          if (raw is! Map) {
            return const Center(child: Text("Invalid notification data"));
          }

          final entries = raw.entries.toList().reversed.toList();

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: entries.length,
            itemBuilder: (context, index) {
              final key = entries[index].key;
              final value = entries[index].value;

              if (value is! Map) return const SizedBox();

              final item = Map<String, dynamic>.from(value);

              final Map readBy = item["readBy"] ?? {};
              final bool isRead = readBy[uid] == true;

              return notificationTile(
                icon: getIcon(item["type"]),
                title: item["title"] ?? "",
                subtitle: item["message"] ?? "",
                time: formatTime(item["createdAt"]),
                isRead: isRead,
                onTap: () async {
                  await notifyDb.child(key).child("readBy").update({uid: true});

                  final String type = item["type"] ?? "";
                  final String itemId = item["targetId"] ?? ""; 

                  if (itemId.isEmpty) return;

                  openDetailsPage(context, type, itemId);
                },
              );
            },
          );
        },
      ),
    );
  }

  void openDetailsPage(
    BuildContext context,
    String type,
    String itemId,
  ) async {
    switch (type) {
      case "food":
        final snap = await FirebaseDatabase.instance.ref("foods/$itemId").get();
        if (!snap.exists) return;

        final food = FoodModel.fromMap(
          itemId,
          Map<String, dynamic>.from(snap.value as Map),
        );

        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => FoodDetailsPage(food: food)),
        );
        break;

      case "hotel":
        final snap = await FirebaseDatabase.instance
            .ref("hotels/$itemId")
            .get();
        if (!snap.exists) return;

        final hotel = HotelModel.fromMap(
          itemId,
          Map<String, dynamic>.from(snap.value as Map),
        );

        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => HotelDetailsPage(hotel: hotel)),
        );
        break;

      case "adventure":
        final snap = await FirebaseDatabase.instance
            .ref("adventures/$itemId")
            .get();
        if (!snap.exists) return;

        final adventure = AdventureModel.fromMap(
          itemId,
          Map<String, dynamic>.from(snap.value as Map),
        );

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => AdventureDetailsPage(adventure: adventure),
          ),
        );
        break;

      case "location":
        final snap = await FirebaseDatabase.instance
            .ref("locations/$itemId")
            .get();
        if (!snap.exists) return;

        final location = LocationModel.fromJson(
          Map<String, dynamic>.from(snap.value as Map),
          itemId,
        );

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => LocationDetailsPage(location: location),
          ),
        );
        break;
    }
  }

  // 🔹 ICON BASED ON TYPE
  IconData getIcon(String? type) {
    switch (type) {
      case "hotel":
        return Icons.hotel;
      case "food":
        return Icons.fastfood;
      case "adventure":
        return Icons.hiking;
      case "location":
        return Icons.place;
      default:
        return Icons.notifications;
    }
  }

  // 🔹 TIME FORMAT
  String formatTime(String? iso) {
    if (iso == null) return "";
    try {
      final date = DateTime.parse(iso);
      return DateFormat("dd MMM yyyy, hh:mm a").format(date);
    } catch (_) {
      return "";
    }
  }

   notificationTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required String time,
    required bool isRead,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: primaryColor.withOpacity(0.1),
          child: Icon(icon, color: primaryColor),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: isRead ? FontWeight.normal : FontWeight.bold,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(subtitle),
            const SizedBox(height: 6),
            Text(
              time,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
