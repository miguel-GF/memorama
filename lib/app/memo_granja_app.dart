import 'dart:async';

import 'package:flutter/material.dart';
import 'package:memo_granja/app/app_theme.dart';
import 'package:memo_granja/models/child_profile.dart';
import 'package:memo_granja/repositories/profile_repository.dart';
import 'package:memo_granja/repositories/progress_repository.dart';
import 'package:memo_granja/screens/home_screen.dart';
import 'package:memo_granja/screens/profile_selection_screen.dart';
import 'package:memo_granja/services/audio_service.dart';
import 'package:memo_granja/services/freesound_audio_service.dart';

class MemoGranjaApp extends StatefulWidget {
  const MemoGranjaApp({this.audioService, this.profileRepository, super.key});

  final CelebrationAudioService? audioService;
  final ProfileRepository? profileRepository;

  @override
  State<MemoGranjaApp> createState() => _MemoGranjaAppState();
}

class _MemoGranjaAppState extends State<MemoGranjaApp> {
  late final CelebrationAudioService _audioService;
  late final ProfileRepository _profileRepository;
  ChildProfile? _activeProfile;
  var _loadingProfile = true;

  @override
  void initState() {
    super.initState();
    _audioService = widget.audioService ?? FreesoundCelebrationAudioService();
    _profileRepository = widget.profileRepository ??
        ProfileRepository(legacyProgressRepository: ProgressRepository());
    _loadActiveProfile();
  }

  Future<void> _loadActiveProfile() async {
    final profiles = await _profileRepository.load();
    if (!mounted) return;
    setState(() {
      _activeProfile = profiles.activeProfile;
      _loadingProfile = false;
    });
  }

  void _selectProfile(ChildProfile profile) {
    setState(() => _activeProfile = profile);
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
      home: _loadingProfile
          ? const Scaffold(body: Center(child: CircularProgressIndicator()))
          : _activeProfile == null
              ? ProfileSelectionScreen(
                  repository: _profileRepository,
                  onProfileSelected: _selectProfile,
                )
              : HomeScreen(
                  audioService: _audioService,
                  profile: _activeProfile,
                  profileRepository: _profileRepository,
                ),
    );
  }
}
