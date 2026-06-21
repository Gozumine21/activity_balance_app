import 'package:flutter/material.dart';

import 'screens/root_screen.dart';

void main() {
  runApp(const ActivityBalanceApp());
}

class ActivityBalanceApp extends StatelessWidget {
  const ActivityBalanceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ActivityBalance',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const RootScreen(),
    );
  }
}
