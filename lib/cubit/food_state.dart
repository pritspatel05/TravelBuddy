import '../models/food_model.dart';

abstract class FoodState {}

// ---------------- LOADING ----------------
class FoodLoading extends FoodState {}

// ---------------- LOADED ----------------
class FoodLoaded extends FoodState {
  final List<FoodModel> foods;        // all foods
  final List<FoodModel> popular;      // rating >= 4.5
  final List<FoodModel> recommended;  // top 5 highest rated

  FoodLoaded(
    this.foods,
    this.popular,
    this.recommended,
  );
}

// ---------------- ERROR ----------------
class FoodError extends FoodState {
  final String message;

  FoodError(this.message);
}
