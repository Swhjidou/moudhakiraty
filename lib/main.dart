import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'utils/app_utils.dart';

void main() => runApp(const App());

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'مذكرتي المالية',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: ink, useMaterial3: true),
      builder: (context, child) =>
          Directionality(textDirection: TextDirection.rtl, child: child!),
      home: const HomeScreen(),
    );
  }
}
