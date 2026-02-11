import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'widgets/game_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Force Portrait Mode
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  // Fullscreen
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

  runApp(const JungleEscapeApp());
}

class JungleEscapeApp extends StatelessWidget {
  const JungleEscapeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Jungle Escape Runner',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        primarySwatch: Colors.green,
        fontFamily: 'Verdana', // Check if font exists or use default
      ),
      home: const GameScreen(),
    );
  }
}
