class LocationModel {
  final String id;
  final String name;
  final String img;
  final String category;
  final String city;
  final String state;
  final String country;
  final String description;
  final String bestTime;
  final String weather;
  final double rating;
  final int ratingCount;
  final double lat;
  final double lng;

  LocationModel({
    required this.id,
    required this.name,
    required this.img,
    required this.category,
    required this.city,
    required this.state,
    required this.country,
    required this.description,
    required this.bestTime,
    required this.weather,
    required this.rating,
    required this.ratingCount,
    required this.lat,
    required this.lng,
  });

  factory LocationModel.fromJson(
    Map<String, dynamic> json,
    String id,
  ) {
    return LocationModel(
      id: id,
      name: json['name']?.toString() ?? '',
      img: json['img']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      city: json['city']?.toString() ?? '',
      state: json['state']?.toString() ?? '',
      country: json['country']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      bestTime: json['best_time']?.toString() ?? '',
      weather: json['weather']?.toString() ?? '',
      rating: (json['rating'] ?? 0).toDouble(),
      ratingCount: (json['ratingCount'] ?? 0).toInt(),
      lat: (json['lat'] ?? 0).toDouble(),
      lng: (json['lng'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "name": name,
      "img": img,
      "category": category,
      "city": city,
      "state": state,
      "country": country,
      "description": description,
      "best_time": bestTime,
      "weather": weather,
      "rating": rating,
      "ratingCount": ratingCount,
      "lat": lat,
      "lng": lng,
    };
  }
}
