import '../models/hotel_model.dart';

abstract class HotelState {}

class HotelLoading extends HotelState {}

class HotelLoaded extends HotelState {
  final List<HotelModel> hotels;       // all hotels
  final List<HotelModel> popular;      // rating >= 4.5
  final List<HotelModel> recommended;  // top 5 highest rated

  HotelLoaded(
    this.hotels,
    this.popular,
    this.recommended,
  );
}

class HotelError extends HotelState {
  final String message;
  HotelError(this.message);
}

