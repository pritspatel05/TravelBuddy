import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:travelbuddy/cubit/location_cubit.dart';
// import 'package:travelbuddy/cubit/location_state.dart';
import 'package:travelbuddy/cubit/hotel_cubit.dart';
import 'package:travelbuddy/cubit/hotel_state.dart';
import 'package:travelbuddy/cubit/food_cubit.dart';
// import 'package:travelbuddy/cubit/food_state.dart';
import 'package:travelbuddy/cubit/adventure_cubit.dart';
// import 'package:travelbuddy/cubit/adventure_state.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:travelbuddy/details/adventureDetailsPage.dart';
import 'package:travelbuddy/details/foodDetailsPage.dart';
import 'package:travelbuddy/details/hotelDetailsPage.dart';
import 'package:travelbuddy/details/locationDetailsPage.dart';
import 'package:travelbuddy/models/search_model.dart';
import 'package:travelbuddy/pages/notificationPage.dart';
import 'package:travelbuddy/pages/profilePage.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/hotel_model.dart';
import '../pages/googlemapPage.dart';
import './locationPage.dart';
import './hotelPage.dart';
import './foodPage.dart';
import './adventurePage.dart';
import './popularPage.dart';
import './recommedationPage.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

class TravelHomeScreen extends StatefulWidget {
  const TravelHomeScreen({super.key});

  @override
  State<TravelHomeScreen> createState() => TravelHomeScreenState();
}

class TravelHomeScreenState extends State<TravelHomeScreen> {
  int selectedIndex = 0;
  int selectedTab = -1;
  Box? favBox;
  Box? profileBox;
  List<SearchItem> allSearchItems = [];
  List<SearchItem> filteredSearchItems = [];
  bool isSearching = false;
  String email = "";
  String userName = "";
  File? profileImage;
  final FocusNode searchFocusNode = FocusNode();
  List<HotelModel> recommendedHotels = [];
  List<HotelModel> favoriteList = [];
  TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadHotels();
    initProfileBox();
    initFavorites();
    getUserName();
    searchController.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    searchController.dispose();
    searchFocusNode.dispose();
    super.dispose();
  }

  ///profile dp code
  void initProfileBox() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    profileBox = await Hive.openBox('profile_${user.uid}');
    loadProfileImageFromHive();
  }

  void loadProfileImageFromHive() {
    if (profileBox == null) return;

    final path = profileBox!.get('profileImagePath');
    if (path != null && File(path).existsSync()) {
      setState(() {
        profileImage = File(path);
      });
    }
  }

  // PICK IMAGE
  handlePermissions() async {
    final camera = await Permission.camera.request();

    final photos = await Permission.photos.request();
    final storage = await Permission.storage.request();

    return camera.isGranted && (photos.isGranted || storage.isGranted);
  }

  void pickFromCamera() async {
    if (await handlePermissions()) {
      final img = await ImagePicker().pickImage(source: ImageSource.camera);
      if (img != null) {
        final file = File(img.path);

        setState(() => profileImage = file);

        profileBox?.put('profileImagePath', img.path);
      }
    }
  }

  void pickFromGallery() async {
    if (await handlePermissions()) {
      final img = await ImagePicker().pickImage(source: ImageSource.gallery);
      if (img != null) {
        final file = File(img.path);

        setState(() => profileImage = file);

        profileBox?.put('profileImagePath', img.path);
      }
    }
  }

  // GET USERNAME
  void getUserName() {
    final user = FirebaseAuth.instance.currentUser;

    setState(() {
      userName = user?.displayName ?? "Traveller";
      email = user?.email ?? "Not Available";
    });
  }

  profileHeader() {
    return Row(
      children: [
        GestureDetector(
          onTap: () => showModalBottomSheet(
            context: context,
            backgroundColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
            ),
            builder: (_) => profileSheet(),
          ),
          child: CircleAvatar(
            radius: 22,
            backgroundImage: profileImage != null
                ? FileImage(profileImage!)
                : AssetImage("assets/images/log.webp") as ImageProvider,
          ),
        ),
        SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Hi $userName",
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
            Text(
              "Good Morning",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        Spacer(),
        StreamBuilder<DatabaseEvent>(
          stream: FirebaseDatabase.instance
              .ref("notifications")
              .orderByChild("read")
              .equalTo(false)
              .onValue,
          builder: (context, snapshot) {
            int unreadCount = 0;

            if (snapshot.hasData) {
              final value = snapshot.data!.snapshot.value;

              if (value is Map) {
                unreadCount = value.length;
              }
            }

            return Stack(
              children: [
                IconButton(
                  icon: Icon(
                    unreadCount > 0
                        ? Icons.notifications
                        : Icons.notifications_none,
                    size: 28,
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => NotificationPage()),
                    );
                  },
                ),

                if (unreadCount > 0)
                  Positioned(
                    right: 6,
                    top: 6,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 18,
                        minHeight: 18,
                      ),
                      child: Center(
                        child: Text(
                          unreadCount > 9 ? "9+" : unreadCount.toString(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }

  // PROFILE SHEET
  profileSheet() {
    return Container(
      height: 200,
      padding: EdgeInsets.all(20),
      margin: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
      ),
      child: Column(
        children: [
          Text(
            "Choose Profile Image",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              GestureDetector(
                onTap: () {
                  Navigator.pop(context);
                  pickFromCamera();
                },
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 34,
                      backgroundColor: Colors.blue.withOpacity(0.15),
                      child: Icon(
                        Icons.camera_alt_rounded,
                        size: 30,
                        color: Colors.blue,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text("Camera"),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () {
                  Navigator.pop(context);
                  pickFromGallery();
                },
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 34,
                      backgroundColor: Colors.orange.withOpacity(0.2),
                      child: Icon(
                        Icons.photo_rounded,
                        size: 30,
                        color: Colors.orange,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text("Gallery"),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /////searchbar code
  void searchAll(String query) {
    if (query.trim().isEmpty) {
      setState(() {
        filteredSearchItems = [];
        isSearching = false;
      });
      return;
    }

    final q = query.toLowerCase();

    setState(() {
      filteredSearchItems = allSearchItems.where((item) {
        return item.name.toLowerCase().contains(q) ||
            item.city.toLowerCase().contains(q) ||
            item.state.toLowerCase().contains(q) ||
            item.description.toLowerCase().contains(q);
      }).toList();

      isSearching = true;
    });
  }

  void buildSearchData() async {
    final List<SearchItem> items = [];
    final db = FirebaseDatabase.instance.ref();

    load(String path, String type) async {
      final snapshot = await db.child(path).get();
      if (!snapshot.exists) return;

      final data = Map<String, dynamic>.from(snapshot.value as Map);
      data.forEach((key, value) {
        final v = Map<String, dynamic>.from(value);
        items.add(
          SearchItem(
            id: key,
            name: v["name"] ?? "",
            city: v["city"] ?? "",
            state: v["state"] ?? "",
            img: v["img"] ?? "",
            description: v["description"] ?? "",
            type: type,
          ),
        );
      });
    }

    await load("hotels", "hotel");
    await load("locations", "location");
    await load("foods", "food");
    await load("adventures", "adventure");

    setState(() => allSearchItems = items);
  }

  searchBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      height: 55,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.search, color: Colors.grey),
          const SizedBox(width: 10),

          Expanded(
            child: TextField(
              controller: searchController,
              focusNode: searchFocusNode,
              onChanged: searchAll,
              decoration: const InputDecoration(
                border: InputBorder.none,
                hintText: "Discover a city",
              ),
            ),
          ),

          if (searchController.text.isNotEmpty)
            GestureDetector(
              onTap: () {
                searchController.clear();
                searchFocusNode.unfocus();
                setState(() {
                  filteredSearchItems.clear();
                  isSearching = false;
                });
              },
              child: const Icon(Icons.close, color: Colors.grey),
            ),
        ],
      ),
    );
  }

  Widget searchResultWidget() {
    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8)],
      ),
      child: filteredSearchItems.isEmpty
          ? const Text("No results found")
          : Column(
              children: filteredSearchItems.map((item) {
                return ListTile(
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      item.img,
                      height: 45,
                      width: 45,
                      fit: BoxFit.cover,
                    ),
                  ),
                  title: Text(item.name),
                  subtitle: Text(
                    "${item.city}, ${item.state} • ${item.type.toUpperCase()}",
                  ),
                  onTap: () {
                    openFromSearch(item);
                  },
                );
              }).toList(),
            ),
    );
  }

  void openFromSearch(SearchItem item) {
    searchFocusNode.unfocus();
    searchController.clear();
    setState(() {
      isSearching = false;
      filteredSearchItems.clear();
    });

    switch (item.type) {
      case "hotel":
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => HotelDetailsPage(
              hotel: context.read<HotelCubit>().getById(item.id),
            ),
          ),
        );
        break;

      case "food":
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => FoodDetailsPage(
              food: context.read<FoodCubit>().getById(item.id),
            ),
          ),
        );
        break;

      case "location":
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => LocationDetailsPage(
              location: context.read<LocationCubit>().getById(item.id),
            ),
          ),
        );
        break;

      case "adventure":
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => AdventureDetailsPage(
              adventure: context.read<AdventureCubit>().getById(item.id),
            ),
          ),
        );
        break;
    }
  }

  // CATEGORY SECTION
  category() {
    final List<Map<String, dynamic>> tabs = [
      {"label": "Location", "icon": Icons.location_on},
      {"label": "Hotels", "icon": Icons.hotel},
      {"label": "Food", "icon": Icons.restaurant},
      {"label": "Adventure", "icon": Icons.hiking},
    ];

    return Container(
      height: 55,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: tabs.length,
        itemBuilder: (context, index) {
          final bool isSelected = selectedTab == index;

          return GestureDetector(
            onTap: () async {
              setState(() => selectedTab = index);

              switch (tabs[index]["label"]) {
                case "Location":
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => LocationPage()),
                  );
                  break;
                case "Hotels":
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => HotelPage()),
                  );
                  break;
                case "Food":
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => FoodPage()),
                  );
                  break;
                case "Adventure":
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => AdventurePage()),
                  );
                  break;
              }
              setState(() {
                selectedTab = -1;
              });
            },
            child: Container(
              margin: EdgeInsets.symmetric(horizontal: 6),
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: isSelected ? Color(0xffECE8FF) : Colors.white,
                borderRadius: BorderRadius.circular(25),
              ),
              child: Row(
                children: [
                  Icon(
                    tabs[index]["icon"],
                    size: 18,
                    color: Colors.grey.shade600,
                  ),
                  SizedBox(width: 6),
                  Text(
                    tabs[index]["label"],
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  ///popular  in new page
  // FAVORITE PAGE
  favoritePage() {
    return Column(
      children: [
        SizedBox(height: 55),
        Text(
          "Favourite Hotels",
          style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 10),

        if (favoriteList.isEmpty)
          Expanded(
            child: Center(
              child: Column(
                children: [
                  SizedBox(height: 100),
                  Icon(
                    Icons.favorite_border,
                    size: 100,
                    color: Colors.grey.shade400,
                  ),
                  SizedBox(height: 20),
                  Text(
                    "No favourites yet!",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 5),
                  Text(
                    "Tap the heart icon to add a hotel.",
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ),
          )
        else
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.symmetric(horizontal: 20),
              itemCount: favoriteList.length,
              itemBuilder: (context, index) {
                final item = favoriteList[index];

                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => HotelDetailsPage(
                          hotel: item, // ✅ Direct model pass
                        ),
                      ),
                    );
                  },
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 22),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 12,
                          offset: Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Stack(
                          children: [
                            ClipRRect(
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(22),
                              ),
                              child: Image.network(
                                item.img,
                                height: 200,
                                width: double.infinity,
                                fit: BoxFit.cover,
                              ),
                            ),

                            // ❤️ Remove favourite button
                            Positioned(
                              top: 12,
                              right: 12,
                              child: GestureDetector(
                                onTap: () {
                                  favBox?.delete(item.id);
                                  loadLocalFavorites();

                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        "${item.name} removed from favourites 💔",
                                      ),
                                      backgroundColor: Colors.red,
                                      duration: const Duration(seconds: 1),
                                    ),
                                  );
                                },
                                child: const CircleAvatar(
                                  backgroundColor: Colors.white,
                                  child: Icon(
                                    Icons.favorite,
                                    color: Colors.red,
                                    size: 20,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),

                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.name,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                "₹${item.price}",
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.grey.shade700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  Future<void> initFavorites() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;
    final String uid = user.uid;
    favBox = await Hive.openBox('favorites_$uid');

    loadLocalFavorites();
  }

  // LOAD HOTELS FROM FIREBASE
  void loadHotels() {
    final ref = FirebaseDatabase.instance.ref("hotels");

    ref.onValue.listen((event) {
      final data = event.snapshot.value;

      if (data == null) return;

      List<HotelModel> temp = [];
      (data as Map).forEach((key, value) {
        temp.add(HotelModel.fromMap(key, Map<String, dynamic>.from(value)));
      });

      setState(() => recommendedHotels = temp);
    });
  }

  void toggleFavorite(HotelModel hotel) {
    if (favBox == null) return;

    final isFav = favBox!.containsKey(hotel.id);

    if (isFav) {
      favBox!.delete(hotel.id);
    } else {
      favBox!.put(hotel.id, {
        "id": hotel.id,
        "name": hotel.name,
        "img": hotel.img,
        "price": hotel.price,
        "rating": hotel.rating,
        "lat": hotel.lat,
        "lng": hotel.lng,
      });
    }

    loadLocalFavorites();
  }

  void loadLocalFavorites() {
    if (favBox == null) return;

    List<HotelModel> temp = [];

    for (var key in favBox!.keys) {
      final data = Map<String, dynamic>.from(favBox!.get(key));
      temp.add(HotelModel.fromMap(key, data));
    }

    setState(() => favoriteList = temp);
  }

  // RECOMMENDED HOTELS
  List<HotelModel> getCombinedRecommendations() {
    final state = context.watch<HotelCubit>().state;
    if (state is HotelLoaded) {
      return state.hotels;
    }
    return [];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xffF4F6FA),
      body: IndexedStack(
        index: selectedIndex,
        children: [
          homePage(),
          favoritePage(),
          GoogleMapPage(),
          TravelProfilePage(
            profileImage: profileImage,
            userName: userName,
            email: email,
            pickFromCamera: pickFromCamera,
            pickFromGallery: pickFromGallery,
            onProfileUpdated: (newName) {
              setState(() {
                userName = newName;
              });
            },
          ),
        ],
      ),
      bottomNavigationBar: NavBar(),
    );
  }

  // HOME PAGE UI
  homePage() {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 50),

          profileHeader(),

          SizedBox(height: 25),

          searchBar(),

          if (isSearching) searchResultWidget(),

          SizedBox(height: 25),

          category(),

          SizedBox(height: 25),

          PopularSection(),

          SizedBox(height: 25),

          Text(
            "Recommended",
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),

          SizedBox(height: 15),

          RecommendedSection(
            hotels: getCombinedRecommendations(),
            favoriteList: favoriteList,
            toggleFavorite: toggleFavorite,
          ),

          SizedBox(height: 40),
        ],
      ),
    );
  }

  // NAV BAR
  NavBar() {
    List icons = [
      Icons.home_rounded,
      Icons.favorite_border,
      Icons.location_on_outlined,
      Icons.person_outline,
    ];

    List<String> labels = ["Home", "Favourite", "Map", "Profile"];

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(icons.length, (index) {
          bool selected = selectedIndex == index;

          return GestureDetector(
            onTap: () => setState(() => selectedIndex = index),
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: selected ? 18 : 10,
                vertical: 10,
              ),
              decoration: BoxDecoration(
                color: selected ? Color(0xffE1D8FF) : Colors.transparent,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Icon(
                    icons[index],
                    size: 26,
                    color: selected ? Color(0xff5C3DFF) : Colors.black87,
                  ),
                  if (selected) SizedBox(width: 6),
                  if (selected)
                    Text(
                      labels[index],
                      style: TextStyle(
                        color: Color(0xff5C3DFF),
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}
