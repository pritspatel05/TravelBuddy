import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

const primaryColor = Color(0xff5C3DFF);
const bgColor = Color(0xffF4F6FA);

class AdventureAdminPage extends StatefulWidget {
  const AdventureAdminPage({super.key});

  @override
  State<AdventureAdminPage> createState() => _AdventureAdminPageState();
}

class _AdventureAdminPageState extends State<AdventureAdminPage> {
  final DatabaseReference db = FirebaseDatabase.instance.ref().child(
    "adventures",
  );
  final DatabaseReference notifyDb = FirebaseDatabase.instance.ref(
    "notifications",
  );

  // CONTROLLERS
  final name = TextEditingController();
  final img = TextEditingController();
  final city = TextEditingController();
  final stateCtrl = TextEditingController();
  final lat = TextEditingController();
  final lng = TextEditingController();
  final description = TextEditingController();
  final bestTime = TextEditingController();
  final priceRange = TextEditingController();
  final difficultyLevel = TextEditingController();
  final duration = TextEditingController();
  final ageLimit = TextEditingController();
  final safetyLevel = TextEditingController();
  final equipmentProvided = TextEditingController();
  final thingsToCarry = TextEditingController();
  final famousFor = TextEditingController();
  final mapsUrl = TextEditingController();

  String? editingId;
  Future<void> addNotification({
    required String title,
    required String message,
    required String type,
    required String targetId,
  }) async {
    await notifyDb.push().set({
      "type": type, // adventure
      "title": title,
      "message": message,
      "targetId": targetId, // adventure id
      "read": false,
      "createdAt": DateTime.now().toIso8601String(),
    });
  }

  // ---------------- SAFE MAP ----------------
  Map<String, dynamic> safeMap(dynamic value) {
    if (value is Map) {
      return value.map((k, v) => MapEntry(k.toString(), v));
    }
    return {};
  }

  void clearFields() {
    name.clear();
    img.clear();
    city.clear();
    stateCtrl.clear();
    lat.clear();
    lng.clear();
    description.clear();
    bestTime.clear();
    priceRange.clear();
    difficultyLevel.clear();
    duration.clear();
    ageLimit.clear();
    safetyLevel.clear();
    equipmentProvided.clear();
    thingsToCarry.clear();
    famousFor.clear();
    mapsUrl.clear();
    editingId = null;
  }

  // ---------------- SAVE / UPDATE ----------------
  void saveAdventure(BuildContext sheetContext) async {
    if (name.text.isEmpty ||
        img.text.isEmpty ||
        city.text.isEmpty ||
        stateCtrl.text.isEmpty ||
        lat.text.isEmpty ||
        lng.text.isEmpty) {
      showSnackbar("Fill all required fields");
      return;
    }

    final data = {
      "name": name.text.trim(),
      "img": img.text.trim(),
      "city": city.text.trim(),
      "state": stateCtrl.text.trim(),
      "country": "India",
      "lat": double.tryParse(lat.text) ?? 0.0,
      "lng": double.tryParse(lng.text) ?? 0.0,
      "description": description.text.trim(),
      "best_time": bestTime.text.trim(),
      "price_range": priceRange.text.trim(),
      "difficulty_level": difficultyLevel.text.trim(),
      "duration": duration.text.trim(),
      "age_limit": ageLimit.text.trim(),
      "safety_level": safetyLevel.text.trim(),
      "equipment_provided": equipmentProvided.text
          .split(",")
          .map((e) => e.trim())
          .toList(),
      "things_to_carry": thingsToCarry.text
          .split(",")
          .map((e) => e.trim())
          .toList(),
      "famous_for": famousFor.text.split(",").map((e) => e.trim()).toList(),
      "maps_url": mapsUrl.text.trim(),
    };

    final counterRef = FirebaseDatabase.instance.ref("adventure_counter");
    late String newId;

    if (editingId == null) {
      // 🔢 SAFE COUNTER TRANSACTION
      await counterRef.runTransaction((value) {
        final current = (value as int?) ?? 0;
        newId = "adventure_$current";
        return Transaction.success(current + 1);
      });

      await db.child(newId).set({...data, "rating": 0, "ratingCount": 0});

      // 🔔 NOTIFICATION
      await addNotification(
        type: "adventure",
        title: "New Adventure Added",
        message: "Try ${name.text.trim()} in ${city.text.trim()}",
        targetId: newId,
      );

      showSnackbar("✅ Adventure Added");
    } else {
      await db.child(editingId!).update(data);

      // 🔔 UPDATE NOTIFICATION
      await addNotification(
        type: "adventure",
        title: "Adventure Updated",
        message: "${name.text.trim()} details were updated",
        targetId: editingId!,
      );

      showSnackbar("✅ Adventure Updated");
    }

    clearFields();
    Navigator.pop(sheetContext);
  }

  // ---------------- BOTTOM SHEET ----------------
  void openSheet({String? id, dynamic data}) {
    if (id != null) {
      final a = safeMap(data);
      editingId = id;

      name.text = a["name"] ?? "";
      img.text = a["img"] ?? "";
      city.text = a["city"] ?? "";
      stateCtrl.text = a["state"] ?? "";
      lat.text = a["lat"].toString();
      lng.text = a["lng"].toString();
      description.text = a["description"] ?? "";
      bestTime.text = a["best_time"] ?? "";
      priceRange.text = a["price_range"] ?? "";
      difficultyLevel.text = a["difficulty_level"] ?? "";
      duration.text = a["duration"] ?? "";
      ageLimit.text = a["age_limit"] ?? "";
      safetyLevel.text = a["safety_level"] ?? "";
      equipmentProvided.text =
          (a["equipment_provided"] as List?)?.join(", ") ?? "";
      thingsToCarry.text = (a["things_to_carry"] as List?)?.join(", ") ?? "";
      famousFor.text = (a["famous_for"] as List?)?.join(", ") ?? "";
      mapsUrl.text = a["maps_url"] ?? "";
    } else {
      clearFields();
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              children: [
                Text(
                  editingId == null ? "Add Adventure" : "Edit Adventure",
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),

                buildField(name, "Adventure Name", Icons.hiking),
                buildField(img, "Image URL", Icons.image),
                buildField(city, "City", Icons.location_city),
                buildField(stateCtrl, "State", Icons.map),
                buildField(lat, "Latitude", Icons.place),
                buildField(lng, "Longitude", Icons.place),
                buildField(description, "Description", Icons.info),
                buildField(bestTime, "Best Time", Icons.timer),
                buildField(priceRange, "Price Range", Icons.currency_rupee),
                buildField(
                  difficultyLevel,
                  "Difficulty Level",
                  Icons.trending_up,
                ),
                buildField(duration, "Duration", Icons.schedule),
                buildField(ageLimit, "Age Limit", Icons.person),
                buildField(
                  safetyLevel,
                  "Safety Level",
                  Icons.health_and_safety,
                ),
                buildField(
                  equipmentProvided,
                  "Equipment Provided (comma separated)",
                  Icons.list,
                ),
                buildField(
                  thingsToCarry,
                  "Things to Carry (comma separated)",
                  Icons.backpack,
                ),
                buildField(
                  famousFor,
                  "Famous For (comma separated)",
                  Icons.star,
                ),
                buildField(mapsUrl, "Google Maps URL", Icons.map),

                const SizedBox(height: 20),

                ElevatedButton(
                  onPressed: () => saveAdventure(sheetContext),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    minimumSize: const Size(double.infinity, 52),
                  ),
                  child: Text(
                    editingId == null ? "Save Adventure" : "Update Adventure",
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ---------------- DELETE ----------------
void  deleteAdventure(String id) async {
    await db.child(id).remove();

    // 🔔 DELETE NOTIFICATION
    await addNotification(
      type: "adventure",
      title: "Adventure Removed",
      message: "An adventure was removed by admin",
      targetId: id,
    );

    showSnackbar("🗑 Adventure Deleted");
  }

  // ---------------- UI ----------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      floatingActionButton: FloatingActionButton(
        backgroundColor: primaryColor,
        onPressed: () => openSheet(),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: StreamBuilder(
        stream: db.onValue,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final raw = snapshot.data!.snapshot.value;
          if (raw == null) {
            return const Center(child: Text("No adventures found"));
          }

          final map = safeMap(raw);

          return ListView(
            padding: const EdgeInsets.all(12),
            children: map.entries.map((e) {
              final adv = safeMap(e.value);
              return buildAdventureCard(e.key, adv);
            }).toList(),
          );
        },
      ),
    );
  }

  Widget buildAdventureCard(String id, Map<String, dynamic> a) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        leading: Image.network(a["img"] ?? "", width: 60, fit: BoxFit.cover),
        title: Text(a["name"] ?? ""),
        subtitle: Text("${a["city"]}, ${a["state"]}"),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit, color: primaryColor),
              onPressed: () => openSheet(id: id, data: a),
            ),
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () => deleteAdventure(id),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildField(TextEditingController c, String label, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
        controller: c,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
    );
  }

  void showSnackbar(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }
}
