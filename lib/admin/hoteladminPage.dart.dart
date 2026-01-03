import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

const primaryColor = Color(0xff5C3DFF);
const bgColor = Color(0xffF4F6FA);

class HotelAdminPage extends StatefulWidget {
  const HotelAdminPage({super.key});

  @override
  State<HotelAdminPage> createState() => _HotelAdminPageState();
}

class _HotelAdminPageState extends State<HotelAdminPage> {
  final DatabaseReference db = FirebaseDatabase.instance.ref().child("hotels");
  final DatabaseReference notifyDb = FirebaseDatabase.instance.ref(
    "notifications",
  );
   addNotification({
    required String title,
    required String message,
    required String targetId,
  }) async {
    await notifyDb.push().set({
      "type": "hotel",
      "title": title,
      "message": message,
      "targetId": targetId,
      "read": false,
      "createdAt": DateTime.now().toIso8601String(),
    });
  }

  // CONTROLLERS
  final name = TextEditingController();
  final img = TextEditingController();
  final price = TextEditingController();
  final city = TextEditingController();
  final stateCtrl = TextEditingController();
  final lat = TextEditingController();
  final lng = TextEditingController();
  final description = TextEditingController();
  final bestTime = TextEditingController();
  final mapsUrl = TextEditingController();
  final amenities = TextEditingController();

  String selectedCategory = "Luxury";
  String selectedCountry = "India";
  String? editingId;

  final categories = ["Luxury", "Budget", "Resort", "Villa"];

  Map<String, dynamic> safeMap(dynamic value) {
    if (value is Map) {
      return value.map((k, v) => MapEntry(k.toString(), v));
    }
    return {};
  }

  void clearFields() {
    name.clear();
    img.clear();
    price.clear();
    lat.clear();
    lng.clear();
    city.clear();
    stateCtrl.clear();
    description.clear();
    bestTime.clear();
    mapsUrl.clear();
    amenities.clear();

    selectedCategory = "Luxury";
    editingId = null;
  }

  // ---------------- SAVE / UPDATE ----------------
 void saveHotel(BuildContext sheetContext) async {
    if (name.text.isEmpty ||
        img.text.isEmpty ||
        price.text.isEmpty ||
        lat.text.isEmpty ||
        lng.text.isEmpty ||
        stateCtrl.text.isEmpty ||
        city.text.isEmpty) {
      showSnackbar("Fill all required fields");
      return;
    }

    final data = {
      "name": name.text.trim(),
      "img": img.text.trim(),
      "city": city.text.trim(),
      "state": stateCtrl.text.trim(),
      "country": selectedCountry,
      "category": selectedCategory,
      "price": int.tryParse(price.text) ?? 0,
      "lat": double.tryParse(lat.text) ?? 0.0,
      "lng": double.tryParse(lng.text) ?? 0.0,
      "description": description.text.trim(),
      "best_time": bestTime.text.trim(),
      "maps_url": mapsUrl.text.trim(),
      "amenities": amenities.text.split(",").map((e) => e.trim()).toList(),
    };

    // 🔢 COUNTER REF
    final counterRef = FirebaseDatabase.instance.ref("hotel_counter");
    late String newId;

    if (editingId == null) {
      // ✅ TRANSACTION (SAFE)
      await counterRef.runTransaction((value) {
        int current = (value as int?) ?? 0;
        newId = "hotel_$current";
        return Transaction.success(current + 1);
      });

      await db.child(newId).set({
        ...data,
        "rating": 0,
        "ratingCount": 0,
        "nearby": {"places": []},
      });

      // 🔔 NOTIFICATION
      await addNotification(
        title: "New Hotel Added",
        message: "Stay at ${name.text.trim()} in ${city.text.trim()}",
        targetId: newId,
      );

      showSnackbar("✅ Hotel Added");
    } else {
      await db.child(editingId!).update(data);

      await addNotification(
        title: "Hotel Updated",
        message: "${name.text.trim()} details were updated",
        targetId: editingId!,
      );

      showSnackbar("✅ Hotel Updated");
    }

    clearFields();
    Navigator.pop(sheetContext);
  }

 void deleteHotel(String id) async {
    await db.child(id).remove();

    // 🔔 DELETE NOTIFICATION
    await addNotification(
      title: "Hotel Removed",
      message: "A hotel was removed by admin",
      targetId: id,
    );

    showSnackbar("🗑 Hotel Deleted");
  }

  Widget buildHotelCard(String id, Map<String, dynamic> hotel) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            /// 🖼 Image
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                hotel["img"] ?? "",
                width: 80,
                height: 80,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                    Container(width: 80, height: 80, color: Colors.grey[300]),
              ),
            ),

            const SizedBox(width: 12),

            /// 📄 Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// 🏨 Hotel Name
                  Text(
                    hotel["name"] ?? "",
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 4),

                  /// 📍 City & State
                  Text(
                    "${hotel["city"]}, ${hotel["state"]}",
                    style: const TextStyle(color: Colors.grey),
                  ),

                  const SizedBox(height: 6),

                  /// 🏷 Category Chip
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
                      hotel["category"] ?? "",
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

            /// ✏️ Actions
            Column(
              children: [
                IconButton(
                  icon: const Icon(Icons.edit, color: primaryColor),
                  onPressed: () => openSheet(id: id, data: hotel),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => deleteHotel(id),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- BOTTOM SHEET ----------------
  void openSheet({String? id, dynamic data}) {
    if (id != null) {
      final h = safeMap(data);
      editingId = id;

      name.text = h["name"] ?? "";
      img.text = h["img"] ?? "";
      price.text = h["price"].toString();
      stateCtrl.text = h["state"].toString();
      city.text = h["city"].toString();
      lat.text = h["lat"].toString();
      lng.text = h["lng"].toString();
      description.text = h["description"] ?? "";
      bestTime.text = h["best_time"] ?? "";
      mapsUrl.text = h["maps_url"] ?? "";
      amenities.text = (h["amenities"] as List?)?.join(", ") ?? "";
      selectedCategory = h["category"] ?? "Luxury";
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
                  editingId == null ? "Add Hotel" : "Edit Hotel",
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),

                buildField(name, "Hotel Name", Icons.hotel),
                buildField(img, "Image URL", Icons.image),
                buildField(stateCtrl, "State", Icons.map),
                buildField(city, "City", Icons.location_city),
                buildField(price, "Price per night", Icons.currency_rupee),
                buildField(lat, "Latitude", Icons.place),
                buildField(lng, "Longitude", Icons.place),
                buildField(description, "Description", Icons.info),
                buildField(bestTime, "Best Time", Icons.timer),
                buildField(
                  amenities,
                  "Amenities (comma separated)",
                  Icons.list,
                ),
                buildField(mapsUrl, "Google Maps URL", Icons.map),

                const SizedBox(height: 14),

                DropdownButtonFormField(
                  value: selectedCategory,
                  items: categories
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) => setState(() => selectedCategory = v!),
                  decoration: const InputDecoration(labelText: "Category"),
                ),

                const SizedBox(height: 20),

                ElevatedButton(
                  onPressed: () => saveHotel(sheetContext),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    minimumSize: const Size(double.infinity, 52),
                  ),
                  child: Text(
                    editingId == null ? "Save Hotel" : "Update Hotel",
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
            return const Center(child: Text("No hotels found"));
          }

          final map = safeMap(raw);
          return ListView(
            padding: const EdgeInsets.all(12),
            children: map.entries.map((e) {
              final hotel = safeMap(e.value);
              return buildHotelCard(e.key, hotel);
            }).toList(),
          );
        },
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


// import 'package:flutter/material.dart';
// import 'package:firebase_database/firebase_database.dart';

// const primaryColor = Color(0xff5C3DFF);
// const bgColor = Color(0xffF4F6FA);

// class HotelAdminPage extends StatefulWidget {
//   const HotelAdminPage({super.key});

//   @override
//   State<HotelAdminPage> createState() => _HotelAdminPageState();
// }

// class _HotelAdminPageState extends State<HotelAdminPage> {
//   final DatabaseReference db = FirebaseDatabase.instance.ref().child("hotels");

//   // CONTROLLERS
//   final name = TextEditingController();
//   final img = TextEditingController();
//   final city = TextEditingController();
//   final stateCtrl = TextEditingController();
//   final price = TextEditingController();
//   final lat = TextEditingController();
//   final lng = TextEditingController();
//   final description = TextEditingController();
//   final bestTime = TextEditingController();
//   final mapsUrl = TextEditingController();
//   final amenities = TextEditingController(); // comma separated

//   String selectedCategory = "Luxury";
//   String selectedCountry = "India";
//   String? editingId;

//   final categories = ["Luxury", "Budget", "Resort", "Villa"];

//   // ---------------- SAFE MAP ----------------
//   Map<String, dynamic> safeMap(dynamic value) {
//     if (value is Map) {
//       return value.map((k, v) => MapEntry(k.toString(), v));
//     }
//     return {};
//   }

//   void clearFields() {
//     name.clear();
//     img.clear();
//     city.clear();
//     stateCtrl.clear();
//     price.clear();
//     lat.clear();
//     lng.clear();
//     description.clear();
//     bestTime.clear();
//     mapsUrl.clear();
//     amenities.clear();
//     editingId = null;
//     selectedCategory = "Luxury";
//   }

//   // ---------------- SAVE / UPDATE ----------------
//   Future<void> saveHotel(BuildContext sheetContext) async {
//     if (name.text.isEmpty ||
//         img.text.isEmpty ||
//         city.text.isEmpty ||
//         stateCtrl.text.isEmpty ||
//         price.text.isEmpty ||
//         lat.text.isEmpty ||
//         lng.text.isEmpty) {
//       showSnackbar("Fill all required fields");
//       return;
//     }

//     final data = {
//       "name": name.text.trim(),
//       "img": img.text.trim(),
//       "city": city.text.trim(),
//       "state": stateCtrl.text.trim(),
//       "country": selectedCountry,
//       "category": selectedCategory,
//       "price": int.parse(price.text),
//       "lat": double.parse(lat.text),
//       "lng": double.parse(lng.text),
//       "description": description.text.trim(),
//       "best_time": bestTime.text.trim(),
//       "maps_url": mapsUrl.text.trim(),
//       "amenities": amenities.text.split(",").map((e) => e.trim()).toList(),
//     };

//     if (editingId == null) {
//       final id = db.push().key!;
//       await db.child(id).set({
//         ...data,
//         "rating": 0,
//         "ratingCount": 0,
//         "nearby": {"places": []},
//       });
//       showSnackbar("✅ Hotel Added");
//     } else {
//       await db.child(editingId!).update(data);
//       showSnackbar("✅ Hotel Updated");
//     }

//     clearFields();
//     Navigator.pop(sheetContext);
//   }

//   // ---------------- BOTTOM SHEET ----------------
//   void openSheet({String? id, dynamic data}) {
//     if (id != null) {
//       final h = safeMap(data);
//       editingId = id;
//       name.text = h["name"] ?? "";
//       img.text = h["img"] ?? "";
//       city.text = h["city"] ?? "";
//       stateCtrl.text = h["state"] ?? "";
//       price.text = h["price"].toString();
//       lat.text = h["lat"].toString();
//       lng.text = h["lng"].toString();
//       description.text = h["description"] ?? "";
//       bestTime.text = h["best_time"] ?? "";
//       mapsUrl.text = h["maps_url"] ?? "";
//       amenities.text = (h["amenities"] as List?)?.join(", ") ?? "";
//       selectedCategory = h["category"] ?? "Luxury";
//     } else {
//       clearFields();
//     }

//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
//       ),
//       builder: (sheetContext) {
//         return Padding(
//           padding: EdgeInsets.only(
//             left: 20,
//             right: 20,
//             top: 20,
//             bottom: MediaQuery.of(context).viewInsets.bottom + 20,
//           ),
//           child: SingleChildScrollView(
//             child: Column(
//               children: [
//                 Text(
//                   editingId == null ? "Add Hotel" : "Edit Hotel",
//                   style: const TextStyle(
//                     fontSize: 22,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//                 const SizedBox(height: 20),

//                 buildField(name, "Hotel Name", Icons.hotel),
//                 buildField(img, "Image URL", Icons.image),
//                 buildField(city, "City", Icons.location_city),
//                 buildField(stateCtrl, "State", Icons.map),
//                 buildField(price, "Price per night", Icons.currency_rupee),
//                 buildField(lat, "Latitude", Icons.place),
//                 buildField(lng, "Longitude", Icons.place),
//                 buildField(description, "Description", Icons.info),
//                 buildField(bestTime, "Best Time", Icons.timer),
//                 buildField(
//                   amenities,
//                   "Amenities (comma separated)",
//                   Icons.list,
//                 ),
//                 buildField(mapsUrl, "Google Maps URL", Icons.map),

//                 const SizedBox(height: 14),

//                 DropdownButtonFormField(
//                   value: selectedCategory,
//                   items: categories
//                       .map((c) => DropdownMenuItem(value: c, child: Text(c)))
//                       .toList(),
//                   onChanged: (v) => setState(() {
//                     selectedCategory = v!;
//                   }),
//                   decoration: const InputDecoration(
//                     labelText: "Category",
//                     border: OutlineInputBorder(),
//                   ),
//                 ),

//                 const SizedBox(height: 20),

//                 ElevatedButton(
//                   onPressed: () => saveHotel(sheetContext),
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: primaryColor,
//                     minimumSize: const Size(double.infinity, 52),
//                   ),
//                   child: Text(
//                     editingId == null ? "Save Hotel" : "Update Hotel",
//                     style: const TextStyle(color: Colors.white),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         );
//       },
//     );
//   }

//   // ---------------- DELETE ----------------
//   Future<void> deleteHotel(String id) async {
//     await db.child(id).remove();
//     showSnackbar("🗑 Hotel Deleted");
//   }

//   // ---------------- UI ----------------
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: bgColor,
//       floatingActionButton: FloatingActionButton(
//         backgroundColor: primaryColor,
//         onPressed: () => openSheet(),
//         child: const Icon(Icons.add, color: Colors.white),
//       ),
//       body: StreamBuilder(
//         stream: db.onValue,
//         builder: (context, snapshot) {
//           if (!snapshot.hasData) {
//             return const Center(child: CircularProgressIndicator());
//           }

//           final raw = snapshot.data!.snapshot.value;
//           if (raw == null) {
//             return const Center(child: Text("No hotels found"));
//           }

//           final map = safeMap(raw);

//           return ListView(
//             padding: const EdgeInsets.all(12),
//             children: map.entries.map((e) {
//               final hotel = safeMap(e.value);
//               return buildHotelCard(e.key, hotel);
//             }).toList(),
//           );
//         },
//       ),
//     );
//   }

//   Widget buildHotelCard(String id, Map<String, dynamic> h) {
//     return Card(
//       margin: const EdgeInsets.only(bottom: 14),
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//       child: ListTile(
//         leading: Image.network(h["img"] ?? "", width: 60, fit: BoxFit.cover),
//         title: Text(h["name"] ?? ""),
//         subtitle: Text("${h["city"]}, ${h["state"]}"),
//         trailing: Row(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             IconButton(
//               icon: const Icon(Icons.edit, color: primaryColor),
//               onPressed: () => openSheet(id: id, data: h),
//             ),
//             IconButton(
//               icon: const Icon(Icons.delete, color: Colors.red),
//               onPressed: () => deleteHotel(id),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget buildField(TextEditingController c, String label, IconData icon) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 14),
//       child: TextField(
//         controller: c,
//         decoration: InputDecoration(
//           labelText: label,
//           prefixIcon: Icon(icon),
//           border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
//         ),
//       ),
//     );
//   }

//   void showSnackbar(String msg) {
//     ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
//   }
// }