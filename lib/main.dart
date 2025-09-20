import 'package:flutter/material.dart';
import 'screens/tts_screen.dart';

void main() {
  runApp(const PollinationsTtsApp());
}

class PollinationsTtsApp extends StatelessWidget {
  const PollinationsTtsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pollinations TTS',
      theme: ThemeData(
        primarySwatch: Colors.indigo,
      ),
      home: const TtsScreen(),
    );
  }
}
