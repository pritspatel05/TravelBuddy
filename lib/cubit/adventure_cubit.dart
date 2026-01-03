import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_database/firebase_database.dart';
import '../models/adventure_model.dart';
import '../repositories/adventure_repository.dart';
import 'adventure_state.dart';

class AdventureCubit extends Cubit<AdventureState> {
  final AdventureRepository repository;
  final DatabaseReference db = FirebaseDatabase.instance.ref("adventures");

  AdventureCubit(this.repository) : super(AdventureLoading());

  // ================= REALTIME LISTENER =================
  void startRealtimeListener() {
    db.onValue.listen((event) async {
      try {
        // 🔥 Fetch all adventures from repository
        List<AdventureModel> adventures = await repository.fetchAdventures();

        // ⭐ Popular Adventures (rating >= 4.5)
        final popularAdventures = adventures
            .where((a) => a.rating >= 4.5)
            .toList();

        // ⭐ Recommended Adventures (Top 5 by rating)
        List<AdventureModel> recommendedAdventures = [...adventures];
        recommendedAdventures.sort((a, b) => b.rating.compareTo(a.rating));
        recommendedAdventures = recommendedAdventures.take(5).toList();

        // 🔥 Emit updated state
        emit(
          AdventureLoaded(adventures, popularAdventures, recommendedAdventures),
        );
      } catch (e) {
        emit(AdventureError("Failed to load adventures: $e"));
      }
    });
  }

  AdventureModel getById(String id) {
    final state = this.state;
    if (state is AdventureLoaded) {
      return state.adventures.firstWhere((e) => e.id == id);
    }
    throw Exception("Adventure not found");
  }
}
