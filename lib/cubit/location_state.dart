import '../models/location_model.dart';

abstract class LocationState {}

class LocationInitial extends LocationState {}

class LocationLoading extends LocationState {}

class LocationLoaded extends LocationState {
  final List<LocationModel> locations;    
  final List<LocationModel> popular;      
  final List<LocationModel> recommended;   

  LocationLoaded(
    this.locations,
    this.popular,
    this.recommended,
  );
}

class LocationError extends LocationState {
  final String message;
  LocationError(this.message);
}
