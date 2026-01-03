import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/hotel_cubit.dart';
import '../cubit/hotel_state.dart';

class LuxuryPage extends StatelessWidget {
  const LuxuryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    // RESPONSIVE GRID COUNT
    int gridCount = screenWidth < 500
        ? 2
        : screenWidth < 800
            ? 3
            : 4;

    return Scaffold(
      backgroundColor: const Color(0xffF4F6FA),
      appBar: AppBar(
        title: const Text("Luxury Hotels"),
        backgroundColor: Colors.white,
        elevation: 0,
      ),

      body: Column(
        children: [
          // SEARCH BAR
          Padding(
            padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05, vertical: 10),
            child: Container(
              height: 50,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Row(
                children: [
                  Icon(Icons.search, color: Colors.grey),
                  SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: "Search luxury hotels",
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          Expanded(
            child: BlocBuilder<HotelCubit, HotelState>(
              builder: (context, state) {
                if (state is HotelLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (state is HotelError) {
                  return Center(child: Text(state.message));
                }

                if (state is HotelLoaded) {
                  final hotels = state.hotels
                      .where((hotel) => hotel.category == "Luxury")
                      .toList();

                  return GridView.builder(
                    padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
                    itemCount: hotels.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: gridCount,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                      childAspectRatio: screenWidth < 500 ? 0.72 : 0.80,
                    ),
                    itemBuilder: (context, index) {
                      final hotel = hotels[index];

                      return hotelCard(
                        img: hotel.img,
                        name: hotel.name,
                        location: hotel.state,
                        price: hotel.price.toString(),
                        rating: hotel.rating.toString(),
                        screenWidth: screenWidth,
                      );
                    },
                  );
                }

                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
    );
  }

  // ---------- REUSABLE HOTEL CARD ----------
 hotelCard({
    required String img,
    required String name,
    required String location,
    required String price,
    required String rating,
    required double screenWidth,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // IMAGE
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            child: Image.network(
              img,
              height: screenWidth < 500 ? 110 : 140,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) =>
                  const Icon(Icons.broken_image, size: 40),
            ),
          ),

          const SizedBox(height: 8),

          // NAME
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: screenWidth * 0.036,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          // LOCATION
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            child: Row(
              children: [
                Icon(Icons.location_on,
                    size: screenWidth * 0.030, color: Colors.red),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    location,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: screenWidth * 0.030,
                      color: Colors.grey,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // RATING
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                Icon(Icons.star,
                    size: screenWidth * 0.030, color: Colors.amber),
                const SizedBox(width: 4),
                Text(
                  rating,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: screenWidth * 0.032,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 6),

          // PRICE
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              "₹ $price / night",
              style: TextStyle(
                fontSize: screenWidth * 0.034,
                color: Colors.black87,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
