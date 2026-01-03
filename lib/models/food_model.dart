class FoodModel {
  final String id;
  final String name;
  final String city;
  final String state;
  final String img;
  final double rating;
  final int ratingCount;
  final double lat;
  final double lng;
  final String description;
  final String bestTime;
  final String priceRange;
  final bool isVeg;
  final String spiceLevel;
  final List<String> ingredients;
  final List<String> famousFor;
  final String mapsUrl;

  FoodModel({
    required this.id,
    required this.name,
    required this.city,
    required this.state,
    required this.img,
    required this.rating,
    required this.ratingCount,
    required this.lat,
    required this.lng,
    required this.description,
    required this.bestTime,
    required this.priceRange,
    required this.isVeg,
    required this.spiceLevel,
    required this.ingredients,
    required this.famousFor,
    required this.mapsUrl,
  });

  factory FoodModel.fromMap(String id, Map<String, dynamic> map) {
    return FoodModel(
      id: id,
      name: map['name'] ?? '',
      city: map['city'] ?? '',
      state: map['state'] ?? '',
      img: map['img'] ?? '',
      rating: (map['rating'] ?? 0).toDouble(),
      ratingCount: map['ratingCount'] ?? 0,
      lat: (map['lat'] ?? 0).toDouble(),
      lng: (map['lng'] ?? 0).toDouble(),
      description: map['description'] ?? '',
      bestTime: map['best_time'] ?? '',
      priceRange: map['price_range'] ?? '',
      isVeg: map['isVeg'] ?? true,
      spiceLevel: map['spice_level'] ?? '',
      ingredients: List<String>.from(map['ingredients'] ?? []),
      famousFor: List<String>.from(map['famous_for'] ?? []),
      mapsUrl: map['maps_url'] ?? '',
    );
  }
}
