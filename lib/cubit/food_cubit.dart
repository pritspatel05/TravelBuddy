import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_database/firebase_database.dart';
import '../models/food_model.dart';
import '../repositories/food_repository.dart';
import 'food_state.dart';

class FoodCubit extends Cubit<FoodState> {
  final FoodRepository repository;
  final DatabaseReference db = FirebaseDatabase.instance.ref("foods");

  FoodCubit(this.repository) : super(FoodLoading());

  // ================= REALTIME LISTENER =================
  void startRealtimeListener() {
    db.onValue.listen((event) async {
      try {
        // 🔥 Fetch all foods from repository
        List<FoodModel> foods = await repository.fetchFoods();

        // ⭐ Popular Foods (rating >= 4.5)
        final popularFoods = foods.where((f) => f.rating >= 4.5).toList();

        // ⭐ Recommended Foods (Top 5 by rating)
        List<FoodModel> recommendedFoods = [...foods];
        recommendedFoods.sort((a, b) => b.rating.compareTo(a.rating));
        recommendedFoods = recommendedFoods.take(5).toList();

        // 🔥 Emit state
        emit(FoodLoaded(foods, popularFoods, recommendedFoods));
      } catch (e) {
        emit(FoodError("Failed to load foods: $e"));
      }
    });
  }
  FoodModel getById(String id) {
  final state = this.state;
  if (state is FoodLoaded) {
    return state.foods.firstWhere((e) => e.id == id);
  }
  throw Exception("Food not found");
}

}
