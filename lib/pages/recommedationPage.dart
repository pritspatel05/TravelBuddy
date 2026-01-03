import 'package:flutter/material.dart';
import '../details/hotelDetailsPage.dart';
import '../models/hotel_model.dart';

class RecommendedSection extends StatelessWidget {
  final List<HotelModel> hotels;
  final List<HotelModel> favoriteList;
  final Function(HotelModel hotel) toggleFavorite;

  const RecommendedSection({
    super.key,
    required this.hotels,
    required this.favoriteList,
    required this.toggleFavorite,
  });

  @override
  Widget build(BuildContext context) {
    if (hotels.isEmpty) {
      return const Text("No recommendations found");
    }

    return SizedBox(
      height: 280,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.only(left: 10),
        itemCount: hotels.length,
        itemBuilder: (context, index) {
          final item = hotels[index];
          final bool isFav = favoriteList.any((f) => f.id == item.id);

          return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => HotelDetailsPage(hotel: item),
                ),
              );
            },
            child: Container(
              width: MediaQuery.of(context).size.width * 0.72,
              margin: const EdgeInsets.only(right: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12.withOpacity(0.12),
                    blurRadius: 12,
                    offset: const Offset(0, 5),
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
                          height: 160,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),

                      // ❤️ Favourite button
                      Positioned(
                        right: 12,
                        top: 12,
                        child: GestureDetector(
                          onTap: () {
                            toggleFavorite(item);

                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  isFav
                                      ? "${item.name} removed from favourites 💔"
                                      : "${item.name} added to favourites 💜",
                                ),
                                backgroundColor: isFav
                                    ? Colors.red
                                    : Colors.green,
                                behavior: SnackBarBehavior.floating,
                                margin: const EdgeInsets.all(12),
                                duration: const Duration(seconds: 1),
                              ),
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: const [
                                BoxShadow(color: Colors.black26, blurRadius: 6),
                              ],
                            ),
                            child: Icon(
                              isFav ? Icons.favorite : Icons.favorite_border,
                              size: 20,
                              color: Colors.purple,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      item.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),

                  const SizedBox(height: 5),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      "Start from ₹${item.price}",
                      style: TextStyle(color: Colors.grey.shade600),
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
}
