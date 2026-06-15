import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flow_audio/features/search/presentation/search_screen.dart';

void main() {
  runApp(
    const ProviderScope(
      child: FlowAudioApp(),
    ),
  );
}

class FlowAudioApp extends StatelessWidget {
  const FlowAudioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: search_screen();
    );
  }
}