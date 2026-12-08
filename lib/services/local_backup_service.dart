import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:file_saver/file_saver.dart';
import 'package:memo_granja/models/child_profile.dart';
import 'package:memo_granja/models/progress_snapshot.dart';
import 'package:memo_granja/repositories/profile_repository.dart';
import 'package:memo_granja/repositories/progress_repository.dart';

class BackupResult {
  const BackupResult({required this.completedLevels, this.profileCount = 1});

  final int completedLevels;
  final int profileCount;
}

class BackupExportCanceled implements Exception {
  const BackupExportCanceled();
}

/// File boundary for portable backups. The codec remains testable without a
/// platform picker or saver.
abstract interface class BackupFileGateway {
  Future<String?> save({required String name, required Uint8List bytes});

  Future<Uint8List?> pick();
}

class PlatformBackupFileGateway implements BackupFileGateway {
  const PlatformBackupFileGateway();

  @override
  Future<String?> save({required String name, required Uint8List bytes}) {
    return FileSaver.instance.saveAs(
      name: name.replaceFirst(RegExp(r'\.json$'), ''),
      bytes: bytes,
      fileExtension: 'json',
      mimeType: MimeType.json,
    );
  }

  @override
  Future<Uint8List?> pick() async {
    final selection = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['json'],
      withData: true,
    );
    return selection?.files.single.bytes;
  }
}

class MemoBackupCodec {
  static const appId = 'memo_granja';
  static const schemaVersion = 1;

  static String encode(ProgressSnapshot progress) {
    return jsonEncode({
      'app': appId,
      'schema_version': schemaVersion,
      'exported_at': DateTime.now().toUtc().toIso8601String(),
      'progress': progress.toJson(),
    });
  }

  static String encodeProfiles(ProfileCollection collection) {
    return jsonEncode({
      'app': appId,
      'schema_version': schemaVersion,
      'exported_at': DateTime.now().toUtc().toIso8601String(),
      'profiles': collection.toJson(),
    });
  }

  static ProgressSnapshot decode(String source) {
    final decoded = jsonDecode(source);
    if (decoded is! Map<Object?, Object?> || decoded['app'] != appId) {
      throw const FormatException('Unsupported Memo Granja backup');
    }
    if (decoded['schema_version'] != schemaVersion) {
      throw const FormatException('Unsupported Memo Granja backup version');
    }
    return ProgressSnapshot.fromJson(decoded['progress']);
  }

  static ProfileCollection decodeProfiles(String source) {
    final decoded = jsonDecode(source);
    if (decoded is! Map<Object?, Object?> || decoded['app'] != appId) {
      throw const FormatException('Unsupported Memo Granja backup');
    }
    if (decoded['schema_version'] != schemaVersion) {
      throw const FormatException('Unsupported Memo Granja backup version');
    }
    return ProfileCollection.fromJson(decoded['profiles']);
  }
}

class LocalBackupService {
  LocalBackupService({
    ProgressRepository? progressRepository,
    ProfileRepository? profileRepository,
    BackupFileGateway? files,
  })  : _progressRepository = progressRepository ?? ProgressRepository(),
        _profileRepository = profileRepository,
        _files = files ?? const PlatformBackupFileGateway();

  final ProgressRepository _progressRepository;
  final ProfileRepository? _profileRepository;
  final BackupFileGateway _files;

  Future<BackupResult> exportBackup() async {
    final profileRepository = _profileRepository;
    if (profileRepository != null) {
      final collection = await profileRepository.load();
      final bytes = Uint8List.fromList(
        utf8.encode(MemoBackupCodec.encodeProfiles(collection)),
      );
      final savedPath = await _files.save(name: _fileName(), bytes: bytes);
      if (savedPath == null || savedPath.isEmpty) {
        throw const BackupExportCanceled();
      }
      return BackupResult(
        completedLevels: _completedLevels(collection),
        profileCount: collection.profiles.length,
      );
    }
    final progress = await _progressRepository.load();
    final bytes = Uint8List.fromList(
      utf8.encode(MemoBackupCodec.encode(progress)),
    );
    final savedPath = await _files.save(name: _fileName(), bytes: bytes);
    if (savedPath == null || savedPath.isEmpty) {
      throw const BackupExportCanceled();
    }
    return BackupResult(completedLevels: progress.completedLevels.length);
  }

  Future<BackupResult?> importBackup() async {
    final bytes = await _files.pick();
    if (bytes == null) return null;
    final source = utf8.decode(bytes);
    final profileRepository = _profileRepository;
    if (profileRepository != null) {
      final collection = MemoBackupCodec.decodeProfiles(source);
      await profileRepository.save(collection);
      return BackupResult(
        completedLevels: _completedLevels(collection),
        profileCount: collection.profiles.length,
      );
    }
    final progress = MemoBackupCodec.decode(source);
    await _progressRepository.save(progress);
    return BackupResult(completedLevels: progress.completedLevels.length);
  }

  Future<ProgressSnapshot> restoreDocument(String source) async {
    final progress = MemoBackupCodec.decode(source);
    await _progressRepository.save(progress);
    return progress;
  }

  Future<ProfileCollection> restoreProfilesDocument(String source) async {
    final collection = MemoBackupCodec.decodeProfiles(source);
    final profileRepository = _profileRepository;
    if (profileRepository == null) {
      throw StateError('A profile repository is required for profile backups');
    }
    await profileRepository.save(collection);
    return collection;
  }

  String _fileName() =>
      'memo_granja_backup_${DateTime.now().millisecondsSinceEpoch}.json';

  int _completedLevels(ProfileCollection collection) {
    return collection.profiles.fold<int>(
      0,
      (total, profile) => total + profile.progress.completedLevels.length,
    );
  }
}
