import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:geolocator/geolocator.dart';

import '../details/locationDetailsPage.dart';
import '../details/hotelDetailsPage.dart';
import '../details/foodDetailsPage.dart';
import '../details/adventureDetailsPage.dart';

import '../models/location_model.dart';
import '../models/hotel_model.dart';
import '../models/food_model.dart';
import '../models/adventure_model.dart';

class GoogleMapPage extends StatefulWidget {
  const GoogleMapPage({super.key});

  @override
  State<GoogleMapPage> createState() => _GoogleMapPageState();
}

class _GoogleMapPageState extends State<GoogleMapPage> {
  final FocusNode searchFocusNode = FocusNode();

  // Recent searches
  List<Map<String, dynamic>> recentSearches = [];

  final MapController mapController = MapController();
  final TextEditingController searchController = TextEditingController();
  Timer? _debounce;

  LatLng mapCenter = const LatLng(20.5937, 78.9629);

  // Firebase Data
  List<Map<String, dynamic>> hotels = [];
  List<Map<String, dynamic>> foods = [];
  List<Map<String, dynamic>> adventures = [];
  List<Map<String, dynamic>> locations = [];

  // Search
  List<Map<String, dynamic>> suggestions = [];

  // Map
  List<Marker> markers = [];
  String? selectedCity;
  String selectedCategory = "All";
  bool isLoaded = false;

  // ================= INIT =================
  @override
  void initState() {
    super.initState();
    loadFirebaseData();
    goToUserLocation();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    searchController.dispose();
    super.dispose();
    searchFocusNode.dispose(); // ✅ ADD THIS
  }

  // ================= FIREBASE =================
  void loadFirebaseData() async {
    final db = FirebaseDatabase.instance.ref();

    hotels = await loadMap(db.child("hotels"));
    foods = await loadMap(db.child("foods"));
    adventures = await loadMap(db.child("adventures"));
    locations = await loadMap(db.child("locations"));

    isLoaded = true;
    buildMarkers(null);
    setState(() {});
  }

  Future<List<Map<String, dynamic>>> loadMap(DatabaseReference ref) async {
    final snap = await ref.get();
    if (!snap.exists || snap.value is! Map) return [];

    return (snap.value as Map).values
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  // ================= USER LOCATION =================
  void goToUserLocation() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.deniedForever ||
        permission == LocationPermission.denied)
      return;

    final pos = await Geolocator.getCurrentPosition();
    mapCenter = LatLng(pos.latitude, pos.longitude);
    mapController.move(mapCenter, 12);
    setState(() {});
  }

  // ================= SEARCH =================
  void onSearchChanged(String input) {
    if (!isLoaded) return;

    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      searchPlaces(input);
    });
  }

  void searchPlaces(String input) {
    final query = input.trim().toLowerCase();

    if (query.isEmpty) {
      suggestions.clear();
      setState(() {});
      return;
    }

    final all = [...locations, ...hotels, ...foods, ...adventures];
    final Set<String> unique = {};
    final List<Map<String, dynamic>> result = [];

    for (final e in all) {
      final city = (e["city"] ?? "").toString().toLowerCase();
      final state = (e["state"] ?? "").toString().toLowerCase();

      if (city.contains(query) || state.contains(query)) {
        final key = "$city|$state";
        if (unique.contains(key)) continue;
        unique.add(key);

        result.add({
          "display": "${e["city"]}, ${e["state"]}",
          "lat": e["lat"],
          "lng": e["lng"],
          "city": e["city"],
        });
      }
    }

    suggestions = result;
    setState(() {});
  }

  // ================= MAP =================
  void goToPlace(Map<String, dynamic> place) {
    final lat = double.parse(place["lat"].toString());
    final lng = double.parse(place["lng"].toString());

    mapCenter = LatLng(lat, lng);
    mapController.move(mapCenter, 11);

    selectedCity = place["city"];
    buildMarkers(selectedCity);

    // ✅ SAVE TO RECENT SEARCHES
    recentSearches.removeWhere((e) => e["display"] == place["display"]);
    recentSearches.insert(0, place);

    if (recentSearches.length > 5) {
      recentSearches = recentSearches.take(5).toList();
    }

    searchController.text = place["display"];
    suggestions.clear();
    FocusScope.of(context).unfocus();

    setState(() {});
  }

  void changeCategory(String cat) {
    selectedCategory = cat;
    buildMarkers(selectedCity);
    setState(() {});
  }

  // ================= MARKERS =================
  void buildMarkers(String? city) {
    markers.clear();

    List<Map<String, dynamic>> source;
    switch (selectedCategory) {
      case "Hotels":
        source = hotels;
        break;
      case "Food":
        source = foods;
        break;
      case "Adventures":
        source = adventures;
        break;
      case "Locations":
        source = locations;
        break;
      default:
        source = [...hotels, ...foods, ...adventures, ...locations];
    }

    for (final e in source) {
      if (city != null &&
          e["city"].toString().toLowerCase() != city.toLowerCase())
        continue;

      final lat = double.tryParse(e["lat"].toString());
      final lng = double.tryParse(e["lng"].toString());
      if (lat == null || lng == null) continue;

      markers.add(
        Marker(
          point: LatLng(lat, lng),
          width: 40,
          height: 40,
          child: GestureDetector(
            onTap: () => openDetails(e),
            child: Icon(getIcon(e), color: getColor(e), size: 36),
          ),
        ),
      );
    }
  }

  IconData getIcon(Map<String, dynamic> e) {
    if (hotels.contains(e)) return Icons.hotel;
    if (foods.contains(e)) return Icons.restaurant;
    if (adventures.contains(e)) return Icons.directions_boat;
    return Icons.place;
  }

  Color getColor(Map<String, dynamic> e) {
    if (hotels.contains(e)) return Colors.blue;
    if (foods.contains(e)) return Colors.orange;
    if (adventures.contains(e)) return Colors.green;
    return Colors.red;
  }

  // ================= DETAILS =================
  void openDetails(Map<String, dynamic> item) {
    if (locations.contains(item)) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) =>
              LocationDetailsPage(location: LocationModel.fromJson(item, "")),
        ),
      );
    } else if (hotels.contains(item)) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => HotelDetailsPage(hotel: HotelModel.fromMap("", item)),
        ),
      );
    } else if (foods.contains(item)) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => FoodDetailsPage(food: FoodModel.fromMap("", item)),
        ),
      );
    } else if (adventures.contains(item)) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) =>
              AdventureDetailsPage(adventure: AdventureModel.fromMap("", item)),
        ),
      );
    }
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          GestureDetector(
            onTap: () {
              searchFocusNode.unfocus();
              setState(() {});
            },

            child: FlutterMap(
              mapController: mapController,
              options: MapOptions(initialCenter: mapCenter, initialZoom: 5),
              children: [
                TileLayer(
                  urlTemplate: "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                ),
                MarkerLayer(markers: markers),
              ],
            ),
          ),
          Positioned(
            top: MediaQuery.of(context).padding.top + 10,
            left: 10,
            right: 10,
            child: Column(
              children: [
                searchBar(),
                const SizedBox(height: 6),
                categoryTabs(),

                if (suggestions.isNotEmpty)
                  suggestionList()
                else if (searchFocusNode.hasFocus &&
                    searchController.text.isEmpty &&
                    recentSearches.isNotEmpty)
                  _recentSearches(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  _recentSearches() {
    return Container(
      margin: const EdgeInsets.only(top: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Recent Searches",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                GestureDetector(
                  onTap: () {
                    recentSearches.clear();
                    setState(() {});
                  },
                  child: const Text(
                    "Clear",
                    style: TextStyle(color: Colors.red, fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          ...recentSearches.map(
            (e) => ListTile(
              leading: const Icon(Icons.history),
              title: Text(e["display"]),

              // ✅ REMOVE SINGLE SEARCH
              trailing: IconButton(
                icon: const Icon(Icons.clear, size: 18, color: Colors.grey),
                onPressed: () {
                  recentSearches.remove(e);
                  setState(() {});
                },
              ),

              onTap: () => goToPlace(e),
            ),
          ),
        ],
      ),
    );
  }

  Widget searchBar() {
    return Material(
      elevation: 5,
      borderRadius: BorderRadius.circular(30),
      child: TextField(
        controller: searchController,
        focusNode: searchFocusNode, // ✅ ATTACH FOCUS
        onChanged: (value) {
          onSearchChanged(value);
          setState(() {});
        },
        onTap: () {
          setState(() {}); // 🔥 force recent searches to show
        },
        decoration: InputDecoration(
          hintText: "Search city / state",
          prefixIcon: const Icon(Icons.search),

          suffixIcon: searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    searchController.clear();
                    suggestions.clear();
                    setState(() {});
                  },
                )
              : null,

          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget categoryTabs() {
    final cats = ["All", "Hotels", "Food", "Adventures", "Locations"];

    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: cats.map((c) {
          final selected = selectedCategory == c;
          return GestureDetector(
            onTap: () => changeCategory(c),
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
              decoration: BoxDecoration(
                color: selected ? Colors.blue : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.blue),
              ),
              child: Text(
                c,
                style: TextStyle(color: selected ? Colors.white : Colors.blue),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget suggestionList() {
    return Container(
      margin: const EdgeInsets.only(top: 6),
      constraints: const BoxConstraints(maxHeight: 220),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: ListView.builder(
        itemCount: suggestions.length,
        itemBuilder: (_, i) => ListTile(
          leading: const Icon(Icons.place),
          title: Text(suggestions[i]["display"]),
          onTap: () => goToPlace(suggestions[i]),
        ),
      ),
    );
  }
}
