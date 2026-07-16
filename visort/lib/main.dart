import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'screens/deck_selection_screen.dart';

void main() {
  runApp(const VisortApp());
}

class VisortApp extends StatelessWidget {
  const VisortApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Visort',
      theme: AppTheme.lightTheme,
      debugShowCheckedModeBanner: false,
      home: const DeckSelectionScreen(),
    );
  }
}

