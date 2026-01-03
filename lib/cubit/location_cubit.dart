import 'package:bloc/bloc.dart';
import 'package:firebase_database/firebase_database.dart';
import '../models/location_model.dart';
import 'location_state.dart';

class LocationCubit extends Cubit<LocationState> {
  final DatabaseReference dbRef = FirebaseDatabase.instance.ref("locations");

  LocationCubit() : super(LocationInitial());

  void startRealtimeListener() {
    emit(LocationLoading());

    dbRef.onValue.listen((event) {
      final data = event.snapshot.value;

      if (data == null) {
        emit(LocationLoaded([], [], []));
        return;
      }

      final List<LocationModel> locations = [];

      if (data is Map) {
        data.forEach((key, value) {
          if (value is Map) {
            locations.add(
              LocationModel.fromJson(Map<String, dynamic>.from(value), key),
            );
          }
        });
      }

      final popular = locations.where((l) => l.rating >= 4.5).toList();

      final recommended = List<LocationModel>.from(locations);
      recommended.sort((a, b) => b.rating.compareTo(a.rating));

      emit(LocationLoaded(locations, popular, recommended.take(5).toList()));
    });
  }
  LocationModel getById(String id) {
  final state = this.state;
  if (state is LocationLoaded) {
    return state.locations.firstWhere((e) => e.id == id);
  }
  throw Exception("Location not found");
}

}
