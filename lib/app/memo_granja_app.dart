import 'dart:async';

import 'package:flutter/material.dart';
import 'package:memo_granja/app/app_theme.dart';
import 'package:memo_granja/screens/home_screen.dart';
import 'package:memo_granja/services/audio_service.dart';
import 'package:memo_granja/services/freesound_audio_service.dart';

class MemoGranjaApp extends StatefulWidget {
  const MemoGranjaApp({this.audioService, super.key});

  final CelebrationAudioService? audioService;

  @override
  State<MemoGranjaApp> createState() => _MemoGranjaAppState();
}

class _MemoGranjaAppState extends State<MemoGranjaApp> {
  late final CelebrationAudioService _audioService;

  @override
  void initState() {
    super.initState();
    _audioService = widget.audioService ?? FreesoundCelebrationAudioService();
  }

  @override
  void dispose() {
    unawaited(_audioService.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Memo Granja',
      theme: AppTheme.light,
      home: HomeScreen(audioService: _audioService),
    );
  }
}
