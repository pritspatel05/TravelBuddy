import 'package:firebase_database/firebase_database.dart';
import '../models/hotel_model.dart';

class HotelRepository {
  final DatabaseReference dbRef = FirebaseDatabase.instance.ref().child(
    "hotels",
  );

  // ================= FETCH ALL HOTELS =================
  Future<List<HotelModel>> fetchHotels() async {
    final snapshot = await dbRef.get();
    final data = snapshot.value;

    final List<HotelModel> hotels = [];

    if (data == null) return hotels;

    // 🔹 CASE 1: Firebase returns MAP (your case)
    if (data is Map) {
      data.forEach((key, value) {
        if (value is Map) {
          hotels.add(
            HotelModel.fromMap(
              key.toString(), // hotel_0, hotel_1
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
          hotels.add(
            HotelModel.fromMap(i.toString(), Map<String, dynamic>.from(item)),
          );
        }
      }
    }

    return hotels;
  }

  // ================= POPULAR HOTELS =================
  Future<List<HotelModel>> fetchPopularHotels() async {
    final allHotels = await fetchHotels();
    return allHotels.where((h) => h.rating >= 4.5).toList();
  }

  // ================= RECOMMENDED HOTELS =================
  Future<List<HotelModel>> fetchRecommendedHotels() async {
    final allHotels = await fetchHotels();

    allHotels.sort((a, b) => b.rating.compareTo(a.rating));

    return allHotels.take(5).toList();
  }
}
