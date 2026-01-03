import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_database/firebase_database.dart';
import '../models/hotel_model.dart';
import '../repositories/hotel_repository.dart';
import '../cubit/hotel_state.dart';

class HotelCubit extends Cubit<HotelState> {
  final HotelRepository repository;
  final DatabaseReference db = FirebaseDatabase.instance.ref("hotels");

  HotelCubit(this.repository) : super(HotelLoading());

  void startRealtimeListener() {
    db.onValue.listen((event) async {
      try {
        // 🔥 Fetch all hotels from repository
        List<HotelModel> hotels = await repository.fetchHotels();

        // ⭐ Popular: rating >= 4.5
        final popular = hotels.where((h) => h.rating >= 4.5).toList();

        // ⭐ Recommended: Top 5 highest rated
        List<HotelModel> recommended = [...hotels];
        recommended.sort((a, b) => b.rating.compareTo(a.rating));
        recommended = recommended.take(5).toList();

        // 🔥 Emit new state with all 3 lists
        emit(HotelLoaded(hotels, popular, recommended));
      } catch (e) {
        emit(HotelError("Failed to load hotels: $e"));
      }
    });
  }
  HotelModel getById(String id) {
  final state = this.state;
  if (state is HotelLoaded) {
    return state.hotels.firstWhere((e) => e.id == id);
  }
  throw Exception("Hotel not found");
}

}
