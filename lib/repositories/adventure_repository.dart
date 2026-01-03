import 'package:firebase_database/firebase_database.dart';
import '../models/adventure_model.dart';

class AdventureRepository {
  final DatabaseReference dbRef =
      FirebaseDatabase.instance.ref().child("adventures");

  // ================= FETCH ALL ADVENTURES =================
  Future<List<AdventureModel>> fetchAdventures() async {
    final snapshot = await dbRef.get();
    final data = snapshot.value;

    final List<AdventureModel> adventures = [];

    if (data == null) return adventures;

    // 🔹 CASE 1: Firebase returns MAP (your current structure)
    if (data is Map) {
      data.forEach((key, value) {
        if (value is Map) {
          adventures.add(
            AdventureModel.fromMap(
              key.toString(), // adventure_0, adventure_1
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
          adventures.add(
            AdventureModel.fromMap(
              i.toString(),
              Map<String, dynamic>.from(item),
            ),
          );
        }
      }
    }

    return adventures;
  }

  // ================= POPULAR ADVENTURES =================
  Future<List<AdventureModel>> fetchPopularAdventures() async {
    final allAdventures = await fetchAdventures();
    return allAdventures.where((a) => a.rating >= 4.5).toList();
  }

  // ================= RECOMMENDED ADVENTURES =================
  Future<List<AdventureModel>> fetchRecommendedAdventures() async {
    final allAdventures = await fetchAdventures();

    allAdventures.sort((a, b) => b.rating.compareTo(a.rating));

    return allAdventures.take(6).toList();
  }
}
