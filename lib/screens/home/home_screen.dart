import 'package:flutter/material.dart';

/// Placeholder home screen until the game screens exist (roadmap stage 5).
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Center(
        child: Text('Pixel Bus Loop', style: theme.textTheme.headlineMedium),
      ),
    );
  }
}
