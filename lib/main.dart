import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'features/learning/cubit/learning_cubit.dart';
import 'features/learning/data/learning_repository.dart';
import 'features/learning/screens/home_screen.dart';

void main() => runApp(const LearningApp());

class LearningApp extends StatelessWidget {
  const LearningApp({super.key, this.repository});
  final LearningRepository? repository;
  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) =>
        LearningCubit(repository ?? AssetLearningRepository())..load(),
    child: MaterialApp(
      title: 'Learnspace',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF5265DC)),
        scaffoldBackgroundColor: const Color(0xFFF7F8FC),
        appBarTheme: const AppBarTheme(backgroundColor: Color(0xFFF7F8FC)),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide.none,
          ),
        ),
      ),
      home: const HomeScreen(),
    ),
  );
}
