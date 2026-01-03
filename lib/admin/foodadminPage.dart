import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

const primaryColor = Color(0xff5C3DFF);
const bgColor = Color(0xffF4F6FA);

class FoodAdminPage extends StatefulWidget {
  const FoodAdminPage({super.key});

  @override
  State<FoodAdminPage> createState() => _FoodAdminPageState();
}

class _FoodAdminPageState extends State<FoodAdminPage> {
  final DatabaseReference db = FirebaseDatabase.instance.ref().child("foods");
  final DatabaseReference notifyDb = FirebaseDatabase.instance.ref(
    "notifications",
  );
   addNotification({
    required String title,
    required String message,
    required String targetId,
  }) async {
    await notifyDb.push().set({
      "type": "food",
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
  final city = TextEditingController();
  final stateCtrl = TextEditingController();
  final price = TextEditingController();
  final lat = TextEditingController();
  final lng = TextEditingController();
  final description = TextEditingController();
  final bestTime = TextEditingController();
  final spiceLevel = TextEditingController();
  final ingredients = TextEditingController();
  final mapsUrl = TextEditingController();

  String selectedCategory = "Street Food";
  bool isVeg = true;
  String? editingId;

  final categories = [
    "Street Food",
    "Fast Food",
    "Dessert",
    "Restaurant",
    "Cafe",
  ];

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
    price.clear();
    lat.clear();
    lng.clear();
    description.clear();
    bestTime.clear();
    spiceLevel.clear();
    ingredients.clear();
    mapsUrl.clear();
    isVeg = true;
    selectedCategory = "Street Food";
    editingId = null;
  }

  // ---------------- SAVE / UPDATE ----------------
 void saveFood(BuildContext sheetContext) async {
    if (name.text.isEmpty ||
        img.text.isEmpty ||
        city.text.isEmpty ||
        stateCtrl.text.isEmpty ||
        price.text.isEmpty ||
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
      "category": selectedCategory,
      "price": int.tryParse(price.text) ?? 0,
      "lat": double.tryParse(lat.text) ?? 0.0,
      "lng": double.tryParse(lng.text) ?? 0.0,
      "description": description.text.trim(),
      "best_time": bestTime.text.trim(),
      "spice_level": spiceLevel.text.trim(),
      "isVeg": isVeg,
      "ingredients": ingredients.text.split(",").map((e) => e.trim()).toList(),
      "maps_url": mapsUrl.text.trim(),
    };

    // 🔢 FOOD COUNTER
    final counterRef = FirebaseDatabase.instance.ref("food_counter");
    late String newId;

    if (editingId == null) {
      // ✅ SAFE TRANSACTION
      await counterRef.runTransaction((value) {
        int current = (value as int?) ?? 0;
        newId = "food_$current";
        return Transaction.success(current + 1);
      });

      await db.child(newId).set({...data, "rating": 0, "ratingCount": 0});

      // 🔔 NOTIFICATION
      await addNotification(
        title: "New Food Added",
        message: "Try ${name.text.trim()} in ${city.text.trim()}",
        targetId: newId,
      );

      showSnackbar("✅ Food Added");
    } else {
      await db.child(editingId!).update(data);

      // 🔔 UPDATE NOTIFICATION
      await addNotification(
        title: "Food Updated",
        message: "${name.text.trim()} details were updated",
        targetId: editingId!,
      );

      showSnackbar("✅ Food Updated");
    }

    clearFields();
    Navigator.pop(sheetContext);
  }

  // ---------------- BOTTOM SHEET ----------------
  void openSheet({String? id, dynamic data}) {
    if (id != null) {
      final f = safeMap(data);
      editingId = id;
      name.text = f["name"] ?? "";
      img.text = f["img"] ?? "";
      city.text = f["city"] ?? "";
      stateCtrl.text = f["state"] ?? "";
      price.text = f["price"].toString();
      lat.text = f["lat"].toString();
      lng.text = f["lng"].toString();
      description.text = f["description"] ?? "";
      bestTime.text = f["best_time"] ?? "";
      spiceLevel.text = f["spice_level"] ?? "";
      ingredients.text = (f["ingredients"] as List?)?.join(", ") ?? "";
      mapsUrl.text = f["maps_url"] ?? "";
      isVeg = f["isVeg"] ?? true;
      selectedCategory = f["category"] ?? "Street Food";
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
                  editingId == null ? "Add Food" : "Edit Food",
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),

                buildField(name, "Food Name", Icons.fastfood),
                buildField(img, "Image URL", Icons.image),
                buildField(city, "City", Icons.location_city),
                buildField(stateCtrl, "State", Icons.map),
                buildField(price, "Price", Icons.currency_rupee),
                buildField(lat, "Latitude", Icons.place),
                buildField(lng, "Longitude", Icons.place),
                buildField(description, "Description", Icons.info),
                buildField(bestTime, "Best Time", Icons.timer),
                buildField(
                  spiceLevel,
                  "Spice Level",
                  Icons.local_fire_department,
                ),
                buildField(
                  ingredients,
                  "Ingredients (comma separated)",
                  Icons.list,
                ),
                buildField(mapsUrl, "Google Maps URL", Icons.map),

                const SizedBox(height: 12),

                SwitchListTile(
                  value: isVeg,
                  title: const Text("Vegetarian"),
                  onChanged: (v) => setState(() => isVeg = v),
                ),

                DropdownButtonFormField(
                  value: selectedCategory,
                  items: categories
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) => setState(() {
                    selectedCategory = v!;
                  }),
                  decoration: const InputDecoration(
                    labelText: "Category",
                    border: OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 20),

                ElevatedButton(
                  onPressed: () => saveFood(sheetContext),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    minimumSize: const Size(double.infinity, 52),
                  ),
                  child: Text(
                    editingId == null ? "Save Food" : "Update Food",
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
  void deleteFood(String id) async {
    await db.child(id).remove();

    // 🔔 DELETE NOTIFICATION
    await addNotification(
      title: "Food Removed",
      message: "A food item was removed by admin",
      targetId: id,
    );

    showSnackbar("🗑 Food Deleted");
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
            return const Center(child: Text("No foods found"));
          }

          final map = safeMap(raw);

          return ListView(
            padding: const EdgeInsets.all(12),
            children: map.entries.map((e) {
              final food = safeMap(e.value);
              return buildFoodCard(e.key, food);
            }).toList(),
          );
        },
      ),
    );
  }

  Widget buildFoodCard(String id, Map<String, dynamic> f) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        leading: Image.network(f["img"] ?? "", width: 60, fit: BoxFit.cover),
        title: Text(f["name"] ?? ""),
        subtitle: Text("${f["city"]}, ${f["state"]}"),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit, color: primaryColor),
              onPressed: () => openSheet(id: id, data: f),
            ),
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () => deleteFood(id),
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
