import 'package:flutter/material.dart';

import 'data/log_store.dart';
import 'presentation/log_page.dart';

void main() => runApp(const CarLogApp());

class CarLogApp extends StatelessWidget {
  const CarLogApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Car Service Log',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF146D57)),
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
      ),
      cardTheme: const CardThemeData(margin: EdgeInsets.zero),
    ),
    home: LogPage(store: LogStore()),
  );
}
