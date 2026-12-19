import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'screens/play/play_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const BusLoopApp());
}

/// Root widget of Pixel Bus Loop.
class BusLoopApp extends StatelessWidget {
  const BusLoopApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pixel Bus Loop',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFFF2A900),
        fontFamily: 'Nunito',
      ),
      home: const PlayScreen(),
    );
  }
}
