import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'pages/screen.dart';
import 'firebase_options.dart';
import 'pages/homepage.dart';
import 'cubit/location_cubit.dart';
import 'cubit/hotel_cubit.dart';
import 'cubit/food_cubit.dart';
import 'cubit/adventure_cubit.dart';
import 'repositories/hotel_repository.dart';
import 'repositories/food_repository.dart';
import 'repositories/adventure_repository.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  await Hive.openBox('appState');
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => LocationCubit()..startRealtimeListener()),
        BlocProvider(
          create: (_) => HotelCubit(HotelRepository())..startRealtimeListener(),
        ),
        BlocProvider(
          create: (_) => FoodCubit(FoodRepository())..startRealtimeListener(),
        ),
        BlocProvider(
          create: (_) =>
              AdventureCubit(AdventureRepository())..startRealtimeListener(),
        ),
      ],
      child: MaterialApp(debugShowCheckedModeBanner: false, home: ScreenPage()),
    );
  }
}
