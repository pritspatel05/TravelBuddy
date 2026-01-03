import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/food_model.dart';

const primaryColor = Color(0xff5C3DFF);
const bgColor = Color(0xffF4F6FA);

class FoodDetailsPage extends StatefulWidget {
  final FoodModel food;

  const FoodDetailsPage({super.key, required this.food});

  @override
  State<FoodDetailsPage> createState() => _FoodDetailsPageState();
}

class _FoodDetailsPageState extends State<FoodDetailsPage> {
  double userRating = 0;
  bool isSubmitting = false;
  bool hasRated = false;
  double avgRating = 0;
  int ratingCount = 0;

  @override
  void initState() {
    super.initState();
    avgRating = widget.food.rating;
    ratingCount = widget.food.ratingCount;
    checkUserRating(); // ⭐ ADD THIS
  }

  Future<void> checkUserRating() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final ref = FirebaseDatabase.instance.ref("foods").child(widget.food.id);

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

  // ================= SUBMIT RATING =================
  Future<void> submitRating() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Please login to rate")));
      return;
    }

    if (userRating == 0) return;

    setState(() => isSubmitting = true);

    final ref = FirebaseDatabase.instance.ref("foods").child(widget.food.id);

    final snapshot = await ref.get();
    final data = Map<String, dynamic>.from(snapshot.value as Map);

    final ratings = Map<String, dynamic>.from(data['ratings'] ?? {});

    // ❌ Already rated
    if (ratings.containsKey(user.uid)) {
      setState(() => isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("You already rated this food ⭐")),
      );
      return;
    }

    final double oldAvg = (data['rating'] ?? 0).toDouble();
    final int count = data['ratingCount'] ?? 0;

    final double newAvg = ((oldAvg * count) + userRating) / (count + 1);

    await ref.update({
      "rating": double.parse(newAvg.toStringAsFixed(1)),
      "ratingCount": count + 1,
      "ratings/${user.uid}": userRating,
    });

    setState(() {
      avgRating = double.parse(newAvg.toStringAsFixed(1));
      ratingCount = count + 1;
      isSubmitting = false;
      hasRated = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    double normalizedRating(double value) {
      return (value * 2).round() / 2;
    }

    double displayRating;

    if (hasRated) {
      displayRating = normalizedRating(avgRating); // after submit
    } else if (userRating > 0) {
      displayRating = normalizedRating(userRating); // while selecting
    } else {
      displayRating = 0.0; // before rating
    }

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Column(
          children: [
            // ================= IMAGE HEADER =================
            Stack(
              children: [
                Image.network(
                  widget.food.img,
                  height: size.height * 0.38,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
                Container(
                  height: size.height * 0.38,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withOpacity(0.15),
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

            // ================= CONTENT =================
            Expanded(
              child: Container(
                transform: Matrix4.translationValues(0, -26, 0),
                padding: const EdgeInsets.all(22),
                decoration: const BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ================= TITLE =================
                      Text(
                        widget.food.name,
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 6),

                      Row(
                        children: [
                          const Icon(
                            Icons.location_on,
                            color: primaryColor,
                            size: 18,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            "${widget.food.city}, ${widget.food.state}",
                            style: TextStyle(color: Colors.grey.shade700),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      Row(
                        children: [
                          Icon(
                            widget.food.isVeg ? Icons.eco : Icons.restaurant,
                            color: widget.food.isVeg
                                ? Colors.green
                                : Colors.red,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            widget.food.isVeg ? "Vegetarian" : "Non-Vegetarian",
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          // const Spacer(),
                          // const Icon(Icons.star, color: Colors.amber),
                          // Text("$avgRating ($ratingCount)"),
                        ],
                      ),

                      const SizedBox(height: 24),

                      // ================= DESCRIPTION =================
                      sectionTitle("About Food"),
                      infoCard(Icons.info_outline, widget.food.description),

                      const SizedBox(height: 24),

                      sectionTitle("Best Time"),
                      infoCard(Icons.schedule, widget.food.bestTime),

                      const SizedBox(height: 24),

                      sectionTitle("Price Range"),
                      infoCard(Icons.currency_rupee, widget.food.priceRange),

                      const SizedBox(height: 26),

                      // ================= INGREDIENTS =================
                      sectionTitle("Ingredients"),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: widget.food.ingredients.map((i) {
                          return chipItem(i, primaryColor);
                        }).toList(),
                      ),

                      const SizedBox(height: 26),

                      // ================= FAMOUS FOR =================
                      sectionTitle("Famous For"),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: widget.food.famousFor.map((f) {
                          return chipItem(f, Colors.orange);
                        }).toList(),
                      ),

                      const SizedBox(height: 30),

                      // ================= RATING =================
                      sectionTitle("Your Rating"),
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(22),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black12.withOpacity(0.06),
                              blurRadius: 10,
                            ),
                          ],
                        ),
                        child: Column(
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

                                return IconButton(
                                  icon: Icon(
                                    icon,
                                    color: Colors.amber,
                                    size: 34,
                                  ),
                                  onPressed: hasRated
                                      ? null
                                      : () {
                                          setState(() {
                                            userRating = starIndex.toDouble();
                                          });
                                        },
                                );
                              }),
                            ),
                            Text(
                              "Average: $avgRating ⭐",
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 12),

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

                            // ⭐ SUBMIT BUTTON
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

                      const SizedBox(height: 32),

                      // ================= MAP =================
                      GestureDetector(
                        onTap: () => openMap(widget.food.mapsUrl),
                        child: Container(
                          height: 58,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(22),
                            gradient: const LinearGradient(
                              colors: [Color(0xff6A5CFF), Color(0xff4A36FF)],
                            ),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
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

  // ================= HELPERS =================
  Widget sectionTitle(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      text,
      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
    ),
  );

  Widget infoCard(IconData icon, String text) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
    ),
    child: Row(
      children: [
        Icon(icon, color: primaryColor),
        const SizedBox(width: 12),
        Expanded(child: Text(text)),
      ],
    ),
  );

  Widget chipItem(String text, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    decoration: BoxDecoration(
      color: color.withOpacity(0.12),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Text(text),
  );

  void openMap(String url) async {
    final uri = Uri.parse(url);
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}
