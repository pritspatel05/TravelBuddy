import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
// import 'dart:convert';
// import 'package:http/http.dart' as http;

const primaryColor = Color(0xff5C3DFF);
const bgColor = Color(0xffF4F6FA);

class LocationAdminPage extends StatefulWidget {
  const LocationAdminPage({super.key});

  @override
  State<LocationAdminPage> createState() => _LocationAdminPageState();
}

class _LocationAdminPageState extends State<LocationAdminPage> {
  final DatabaseReference notifyDb = FirebaseDatabase.instance.ref(
    "notifications",
  );

  final DatabaseReference db = FirebaseDatabase.instance.ref().child(
    "locations",
  );

  final name = TextEditingController();
  final img = TextEditingController();
  final stateCtrl = TextEditingController();
  final city = TextEditingController();
  final lat = TextEditingController();
  final lng = TextEditingController();
  final description = TextEditingController();
  final bestTime = TextEditingController();
  final weather = TextEditingController();
  final mapsUrl = TextEditingController();

  String selectedCategory = "Select Category";
  String selectedCountry = "India";
  String? editingId;

  final List<String> categoryList = [
    "Select Category",
    "Beach",
    "Mountain",
    "Desert",
    "Forest",
    "others",
  ];
   addNotification({
    required String title,
    required String message,
    required String type,
  }) async {
    await notifyDb.push().set({
      "type": type,
      "title": title,
      "message": message,
      "read": false,
      "createdAt": DateTime.now().toIso8601String(),
    });
  }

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
    weather.clear();
    mapsUrl.clear();
    selectedCategory = "Select Category";
    selectedCountry = "India";
    editingId = null;
  }

void  saveLocation(BuildContext sheetContext) async {
    // 🔍 Validation
    if (name.text.isEmpty ||
        img.text.isEmpty ||
        city.text.isEmpty ||
        stateCtrl.text.isEmpty ||
        lat.text.isEmpty ||
        lng.text.isEmpty ||
        selectedCategory == "Select Category") {
      showSnackbar("Please fill all required fields");
      return;
    }

    final latitude = double.tryParse(lat.text);
    final longitude = double.tryParse(lng.text);

    if (latitude == null || longitude == null) {
      showSnackbar("Invalid latitude or longitude");
      return;
    }

    final data = {
      "name": name.text.trim(),
      "img": img.text.trim(),
      "state": stateCtrl.text.trim(),
      "city": city.text.trim(),
      "country": selectedCountry,
      "category": selectedCategory,
      "lat": latitude,
      "lng": longitude,
      "description": description.text.trim(),
      "best_time": bestTime.text.trim(),
      "weather": weather.text.trim(),
      "maps_url": mapsUrl.text.trim(),
      "updatedAt": DateTime.now().toIso8601String(),
    };

    try {
      /// ───────────────────────── ADD LOCATION ─────────────────────────
      if (editingId == null) {
        final counterRef = FirebaseDatabase.instance.ref("location_counter");

        late String newId;

        await counterRef.runTransaction((value) {
          int current = (value as int?) ?? 0;
          newId = "loc_$current";
          return Transaction.success(current + 1);
        });

        await db.child(newId).set({
          ...data,
          "createdAt": DateTime.now().toIso8601String(),
          "rating": 0,
          "ratingCount": 0,
          "ratings": {},
          "nearby": {"hotels": [], "foods": [], "adventures": []},
        });

        // 🔔 NOTIFICATION (ADD)
        await addNotification(
          type: "location",
          title: "New Location Added",
          message: "Explore ${name.text.trim()} in ${city.text.trim()}",
        );

        showSnackbar("✅ Location Added Successfully");
      }
      /// ───────────────────────── UPDATE LOCATION ─────────────────────────
      else {
        await db.child(editingId!).update(data);

        // 🔔 NOTIFICATION (UPDATE)
        await addNotification(
          type: "location",
          title: "Location Updated",
          message: "${name.text.trim()} details have been updated by admin",
        );

        showSnackbar("✅ Location Updated Successfully");
      }

      Navigator.pop(sheetContext);
      clearFields();
    } catch (e) {
      debugPrint("SAVE LOCATION ERROR: $e");
      showSnackbar("❌ Failed to save location");
    }
  }

  void openSheet({String? id, dynamic data}) {
    if (id == null) {
      clearFields();
    } else {
      final loc = safeMap(data);
      editingId = id;
      name.text = loc["name"] ?? "";
      img.text = loc["img"] ?? "";
      city.text = loc["city"] ?? "";
      stateCtrl.text = loc["state"] ?? "";
      lat.text = loc["lat"]?.toString() ?? "";
      lng.text = loc["lng"]?.toString() ?? "";
      description.text = loc["description"] ?? "";
      bestTime.text = loc["best_time"] ?? "";
      weather.text = loc["weather"] ?? "";
      mapsUrl.text = loc["maps_url"] ?? "";
      selectedCategory = loc["category"] ?? "Select Category";
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (_, setSheetState) {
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
                      editingId == null ? "Add Location" : "Edit Location",
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 20),

                    buildField(name, "Location Name", Icons.place),
                    buildField(img, "Image URL", Icons.image),
                    buildField(stateCtrl, "State", Icons.map),
                    buildField(city, "City", Icons.location_city),
                    buildField(lat, "Latitude", Icons.place),
                    buildField(lng, "Longitude", Icons.place),
                    buildField(description, "Description", Icons.info),
                    buildField(bestTime, "Best Time", Icons.timer),
                    buildField(weather, "Weather", Icons.cloud),
                    buildField(mapsUrl, "Google Maps URL", Icons.map),

                    DropdownButtonFormField(
                      value: selectedCategory,
                      decoration: const InputDecoration(
                        labelText: "Category",
                        prefixIcon: Icon(Icons.category),
                        filled: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(14)),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      items: categoryList
                          .map(
                            (c) => DropdownMenuItem(value: c, child: Text(c)),
                          )
                          .toList(),
                      onChanged: (v) =>
                          setSheetState(() => selectedCategory = v!),
                    ),

                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () => saveLocation(sheetContext),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        minimumSize: const Size(double.infinity, 52),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(
                        editingId == null ? "Save Location" : "Update Location",
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

void deleteLocation(String id) async {
    await db.child(id).remove();

    await addNotification(
      type: "location",
      title: "Location Removed",
      message: "A location has been removed by admin",
    );

    showSnackbar("🗑 Location Deleted");
  }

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
            return const Center(child: Text("No locations found"));
          }

          final Map<String, Map<String, dynamic>> map = {};
          (raw as Map).forEach((k, v) {
            map[k.toString()] = safeMap(v);
          });

          return ListView(
            padding: const EdgeInsets.all(12),
            children: map.entries.map((e) {
              final loc = e.value;
              return buildLocationCard(e.key, loc);
            }).toList(),
          );
        },
      ),
    );
  }

  Widget buildLocationCard(String id, Map<String, dynamic> loc) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                loc["img"] ?? "",
                width: 80,
                height: 80,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                    Container(width: 80, height: 80, color: Colors.grey[300]),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    loc["name"] ?? "",
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "${loc["city"]}, ${loc["state"]}",
                    style: const TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      loc["category"] ?? "",
                      style: const TextStyle(
                        color: primaryColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Column(
              children: [
                IconButton(
                  icon: const Icon(Icons.edit, color: primaryColor),
                  onPressed: () => openSheet(id: id, data: loc),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => deleteLocation(id),
                ),
              ],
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
          prefixIcon: Icon(icon, color: primaryColor),
          filled: true,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  void showSnackbar(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }
}
