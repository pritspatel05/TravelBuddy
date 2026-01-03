import 'package:firebase_database/firebase_database.dart';
import '../models/food_model.dart';

class FoodRepository {
  final DatabaseReference dbRef =
      FirebaseDatabase.instance.ref().child("foods");

  // ================= FETCH ALL FOODS =================
  Future<List<FoodModel>> fetchFoods() async {
    final snapshot = await dbRef.get();
    final data = snapshot.value;

    final List<FoodModel> foods = [];

    if (data == null) return foods;

    // 🔹 CASE 1: Firebase returns MAP (your current structure)
    if (data is Map) {
      data.forEach((key, value) {
        if (value is Map) {
          foods.add(
            FoodModel.fromMap(
              key.toString(), // food_0, food_1
              Map<String, dynamic>.from(value),
            ),
          );
        }
      });
    }

    // 🔹 CASE 2: Firebase returns LIST (optional safety)
    else if (data is List) {
      for (int i = 0; i < data.length; i++) {
        final item = data[i];
        if (item is Map) {
          foods.add(
            FoodModel.fromMap(
              i.toString(),
              Map<String, dynamic>.from(item),
            ),
          );
        }
      }
    }

    return foods;
  }

  // ================= POPULAR FOODS =================
  Future<List<FoodModel>> fetchPopularFoods() async {
    final allFoods = await fetchFoods();
    return allFoods.where((f) => f.rating >= 4.5).toList();
  }

  // ================= RECOMMENDED FOODS =================
  Future<List<FoodModel>> fetchRecommendedFoods() async {
    final allFoods = await fetchFoods();

    allFoods.sort((a, b) => b.rating.compareTo(a.rating));

    return allFoods.take(6).toList();
  }
}
