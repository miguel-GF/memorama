import 'package:flutter/material.dart';
import 'package:memo_granja/app/app_theme.dart';
import 'package:memo_granja/screens/home_screen.dart';
import 'package:memo_granja/services/audio_service.dart';

class MemoGranjaApp extends StatelessWidget {
  const MemoGranjaApp({this.audioService, super.key});

  final CelebrationAudioService? audioService;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Memo Granja',
      theme: AppTheme.light,
      home: HomeScreen(audioService: audioService),
    );
  }
}
