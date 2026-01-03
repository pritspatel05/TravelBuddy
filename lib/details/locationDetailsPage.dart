import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:firebase_database/firebase_database.dart';
import '../models/location_model.dart';

const primaryColor = Color(0xff5C3DFF);
const bgColor = Color(0xffF4F6FA);

class LocationDetailsPage extends StatefulWidget {
  final LocationModel location;

  const LocationDetailsPage({super.key, required this.location});

  @override
  State<LocationDetailsPage> createState() => LocationDetailsPageState();
}

class LocationDetailsPageState extends State<LocationDetailsPage> {
  double userRating = 0.0;
  double avgRating = 0.0;
  int ratingCount = 0;

  bool isSubmitting = false;
  bool hasRated = false; 

  @override
  void initState() {
    super.initState();
    avgRating = widget.location.rating;
    ratingCount = widget.location.ratingCount;
    checkUserRating(); 
  }

  Future<void> checkUserRating() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final ref = FirebaseDatabase.instance
        .ref("locations")
        .child(widget.location.id);

    final snapshot = await ref.get();
    if (!snapshot.exists) return;

    final data = Map<String, dynamic>.from(snapshot.value as Map);
    final ratings = Map<String, dynamic>.from(data['ratings'] ?? {});

    if (ratings.containsKey(user.uid)) {
      setState(() {
        hasRated = true;
        userRating = (ratings[user.uid]).toDouble();
      });
    }
  }

  Future<void> submitRating() async {
    if (userRating == 0 || hasRated) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Please login to rate")));
      return;
    }

    setState(() => isSubmitting = true);

    try {
      final ref = FirebaseDatabase.instance
          .ref("locations")
          .child(widget.location.id);

      final snapshot = await ref.get();
      if (!snapshot.exists) {
        setState(() => isSubmitting = false);
        return;
      }

      final data = Map<String, dynamic>.from(snapshot.value as Map);
      final ratings = Map<String, dynamic>.from(data['ratings'] ?? {});

      if (ratings.containsKey(user.uid)) {
        setState(() {
          hasRated = true;
          isSubmitting = false;
        });
        return;
      }

      final double oldAvg = (data['rating'] ?? 0).toDouble();
      final int count = (data['ratingCount'] ?? 0);

      final double newAvg = ((oldAvg * count) + userRating) / (count + 1);

      await ref.update({
        "rating": double.parse(newAvg.toStringAsFixed(1)),
        "ratingCount": count + 1,
        "ratings/${user.uid}": userRating,
      });

      setState(() {
        avgRating = double.parse(newAvg.toStringAsFixed(1));
        ratingCount = count + 1;
        hasRated = true;
        isSubmitting = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("⭐ Rating submitted successfully")),
      );
    } catch (e) {
      setState(() => isSubmitting = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final lat = widget.location.lat;
    final lng = widget.location.lng;
    double normalizedRating(double value) {
      return (value * 2).round() / 2;
    }

    double displayRating;

    if (hasRated) {
      displayRating = normalizedRating(avgRating);
    } else if (userRating > 0) {
      displayRating = normalizedRating(userRating);
    } else {
      displayRating = 0.0;
    }

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Column(
          children: [
            Stack(
              children: [
                Hero(
                  tag: widget.location.img,
                  child: Image.network(
                    widget.location.img,
                    height: size.height * 0.38,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    filterQuality: FilterQuality.high,
                  ),
                ),
                Container(
                  height: size.height * 0.38,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withOpacity(0.1),
                        Colors.black.withOpacity(0.65),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  top: 16,
                  left: 16,
                  child: CircleAvatar(
                    backgroundColor: Colors.white,
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                ),
              ],
            ),

            Expanded(
              child: Container(
                transform: Matrix4.translationValues(0, -24, 0),
                padding: const EdgeInsets.all(22),
                decoration: const BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.location.name,
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Row(
                        children: [
                          const Icon(
                            Icons.location_on,
                            color: primaryColor,
                            size: 20,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            "${widget.location.city}, ${widget.location.state}",
                            style: TextStyle(color: Colors.grey.shade700),
                          ),
                        ],
                      ),

                      const SizedBox(height: 28),

                      sectionTitle("Weather"),
                      infoCard(Icons.wb_sunny, widget.location.weather),

                      const SizedBox(height: 24),

                      sectionTitle("Best Time to Visit"),
                      infoCard(Icons.calendar_month, widget.location.bestTime),

                      const SizedBox(height: 28),

                      sectionTitle("Your Rating"),
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(22),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black12.withOpacity(0.08),
                              blurRadius: 12,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: List.generate(5, (index) {
                                final starIndex = index + 1;
                                final double diff = displayRating - index;

                                IconData icon;

                                if (diff >= 1) {
                                  icon = Icons.star_rounded; 
                                } else if (diff >= 0.5) {
                                  icon = Icons.star_half_rounded;
                                } else {
                                  icon = Icons.star_border_rounded; 
                                }

                                return GestureDetector(
                                  onTap: hasRated
                                      ? null
                                      : () {
                                          setState(() {
                                            userRating = starIndex.toDouble();
                                          });
                                        },
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                    ),
                                    child: Icon(
                                      icon,
                                      color: Colors.amber,
                                      size: 40,
                                    ),
                                  ),
                                );
                              }),
                            ),

                            const SizedBox(height: 10),

                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  "Average:",
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  avgRating.toStringAsFixed(1),
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                                const Icon(
                                  Icons.star,
                                  color: Colors.amber,
                                  size: 18,
                                ),
                              ],
                            ),

                            const SizedBox(height: 10),
                            Text(
                              hasRated
                                  ? "You have already rated this place"
                                  : "Tap a star to rate",
                              style: TextStyle(
                                fontSize: 13,
                                color: hasRated
                                    ? Colors.green
                                    : Colors.grey.shade600,
                                fontWeight: FontWeight.w500,
                              ),
                            ),

                            const SizedBox(height: 18),

                            SizedBox(
                              width: double.infinity,
                              height: 50,
                              child: ElevatedButton(
                                onPressed: (hasRated || isSubmitting)
                                    ? null
                                    : submitRating,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: hasRated
                                      ? Colors.grey.shade400
                                      : primaryColor,
                                  elevation: hasRated ? 0 : 4,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                                child: isSubmitting
                                    ? const SizedBox(
                                        height: 22,
                                        width: 22,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : Text(
                                        hasRated
                                            ? "Rating Added"
                                            : "Submit Rating",
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 30),

                      GestureDetector(
                        onTap: () => openMap(lat, lng),
                        child: Container(
                          height: 56,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            gradient: const LinearGradient(
                              colors: [Color(0xff6A5CFF), Color(0xff4A36FF)],
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              Icon(Icons.map, color: Colors.white),
                              SizedBox(width: 10),
                              Text(
                                "View on Google Maps",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget infoCard(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Icon(icon, color: primaryColor, size: 30),
          const SizedBox(width: 14),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }

  void openMap(double lat, double lng) async {
    final url = Uri.parse(
      "https://www.google.com/maps/search/?api=1&query=$lat,$lng",
    );
    await launchUrl(url, mode: LaunchMode.externalApplication);
  }
}
