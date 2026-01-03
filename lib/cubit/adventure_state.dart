import '../models/adventure_model.dart';

abstract class AdventureState {}

// ---------------- LOADING ----------------
class AdventureLoading extends AdventureState {}

// ---------------- LOADED ----------------
class AdventureLoaded extends AdventureState {
  final List<AdventureModel> adventures;   // all adventures
  final List<AdventureModel> popular;      // rating >= 4.5
  final List<AdventureModel> recommended;  // top 5 by rating

  AdventureLoaded(
    this.adventures,
    this.popular,
    this.recommended,
  );
}

// ---------------- ERROR ----------------
class AdventureError extends AdventureState {
  final String message;

  AdventureError(this.message);
}
