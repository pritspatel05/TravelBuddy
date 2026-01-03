class AdventureModel {
  final String id;
  final String name;
  final String city;
  final String state;
  final String country;
  final String img;
  final double rating;
  final int ratingCount;
  final double lat;
  final double lng;
  final String description;
  final String bestTime;
  final String priceRange;
  final String difficultyLevel;
  final String duration;
  final String ageLimit;
  final String safetyLevel;
  final List<String> equipmentProvided;
  final List<String> thingsToCarry;
  final List<String> famousFor;
  final String mapsUrl;

  AdventureModel({
    required this.id,
    required this.name,
    required this.city,
    required this.state,
    required this.country,
    required this.img,
    required this.rating,
    required this.ratingCount,
    required this.lat,
    required this.lng,
    required this.description,
    required this.bestTime,
    required this.priceRange,
    required this.difficultyLevel,
    required this.duration,
    required this.ageLimit,
    required this.safetyLevel,
    required this.equipmentProvided,
    required this.thingsToCarry,
    required this.famousFor,
    required this.mapsUrl,
  });

  // ================= FROM FIREBASE MAP =================
  factory AdventureModel.fromMap(String id, Map<String, dynamic> map) {
    return AdventureModel(
      id: id,
      name: map['name'] ?? '',
      city: map['city'] ?? '',
      state: map['state'] ?? '',
      country: map['country'] ?? '',
      img: map['img'] ?? '',
      rating: (map['rating'] ?? 0).toDouble(),
      ratingCount: map['ratingCount'] ?? 0,
      lat: (map['lat'] ?? 0).toDouble(),
      lng: (map['lng'] ?? 0).toDouble(),
      description: map['description'] ?? '',
      bestTime: map['best_time'] ?? '',
      priceRange: map['price_range'] ?? '',
      difficultyLevel: map['difficulty_level'] ?? '',
      duration: map['duration'] ?? '',
      ageLimit: map['age_limit'] ?? '',
      safetyLevel: map['safety_level'] ?? '',

      equipmentProvided:
          List<String>.from(map['equipment_provided'] ?? []),
      thingsToCarry:
          List<String>.from(map['things_to_carry'] ?? []),
      famousFor:
          List<String>.from(map['famous_for'] ?? []),

      mapsUrl: map['maps_url'] ?? '',
    );
  }
}
