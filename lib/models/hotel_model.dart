class HotelModel {
  final String id;
  final String name;
  final String city;
  final String state;
  final String country;
  final String category;
  final int price;
  final double rating;
  final int ratingCount;
  final String img;
  final double lat;
  final double lng;
  final String description;
  final String bestTime;
  final List<String> amenities;
  final List<String> nearby;

  HotelModel({
    required this.id,
    required this.name,
    required this.city,
    required this.state,
    required this.country,
    required this.category,
    required this.price,
    required this.rating,
    required this.ratingCount,
    required this.img,
    required this.lat,
    required this.lng,
    required this.description,
    required this.bestTime,
    required this.amenities,
    required this.nearby,
  });

  factory HotelModel.fromMap(String id, Map<String, dynamic> map) {
    return HotelModel(
      id: id,
      name: map['name'] ?? "",
      city: map['city'] ?? "",
      state: map['state'] ?? "",
      country: map['country'] ?? "",
      category: map['category'] ?? "",
      price: map['price'] ?? 0,
      rating: (map['rating'] ?? 0).toDouble(),
      ratingCount: map['ratingCount'] ?? 0,
      img: map['img'] ?? "",
      lat: (map['lat'] ?? 0).toDouble(),
      lng: (map['lng'] ?? 0).toDouble(),
      description: map['description'] ?? "No description available",
      bestTime: map['best_time'] ?? "Any time",
      amenities: List<String>.from(map['amenities'] ?? []),
      nearby: List<String>.from(map['nearby']?['places'] ?? []),
    );
  }
}
