import 'package:firebase_database/firebase_database.dart';
import '../models/location_model.dart';

class LocationRepository {
  final DatabaseReference dbRef =
      FirebaseDatabase.instance.ref().child("locations");

  Future<List<LocationModel>> fetchLocations() async {
    final snapshot = await dbRef.get();

    if (!snapshot.exists || snapshot.value == null) {
      return [];
    }

    final data = snapshot.value;

    List<LocationModel> locations = [];
    if (data is Map) {
      data.forEach((key, value) {
        if (value is Map) {
          locations.add(
            LocationModel.fromJson(
              Map<String, dynamic>.from(value),
              key, 
            ),
          );
        }
      });
    }
   return locations;
  }
}
